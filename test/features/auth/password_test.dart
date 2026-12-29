import 'package:double_dat/features/auth/domain/password_rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_routed.dart';

const _good = 'two friends one date';

Finder _box(String key) => find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(EditableText));

Future<void> _confirmEmail(WidgetTester tester) async {
  await tester.enterText(find.byType(EditableText), 'kat@example.test');
  await tester.tap(find.text('Send code'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(EditableText), FakeAuthRepository.validCode);
  await tester.pumpAndSettle();
}

Future<void> _choose(WidgetTester tester, String password, {String? again}) async {
  await tester.enterText(_box('password'), password);
  await tester.enterText(_box('confirmPassword'), again ?? password);
  await tester.pump();
  await tester.ensureVisible(find.text('Continue'));
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
}

void main() {
  test('a password needs 8 characters, must not be common, and has to match', () {
    expect(metPasswordRules('', ''), isEmpty);
    expect(metPasswordRules('short', 'short'), {PasswordRule.notCommon, PasswordRule.matches});
    expect(metPasswordRules('Password123', 'x'), {PasswordRule.longEnough});
    expect(metPasswordRules('aaaaaaaaaa', 'aaaaaaaaaa'), {PasswordRule.longEnough, PasswordRule.matches});
    expect(metPasswordRules(_good, _good), PasswordRule.values.toSet());
  });

  testWidgets('a new account confirms the email, sets a password, then sets up the profile', (tester) async {
    final auth = FakeAuthRepository()..needsPassword = true;
    await pumpRouted(tester, auth: auth, profiles: FakeProfileRepository());
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    await _confirmEmail(tester);
    expect(find.bySemanticsLabel('Set a password'), findsOneWidget);

    await _choose(tester, _good);
    expect(auth.password, _good);
    expect(find.bySemanticsLabel('Tell us about you'), findsOneWidget);
  });

  testWidgets('a password that misses a rule is not sent', (tester) async {
    final auth = FakeAuthRepository(signedInAs: FakeAuthRepository.userIdForEmail)..needsPassword = true;
    await pumpRouted(tester, auth: auth);
    await _choose(tester, _good, again: 'something else');
    expect(auth.password, isNull);
    expect(find.text('Your password needs to check off everything on the list.'), findsOneWidget);
  });

  testWidgets('going back without a password signs out', (tester) async {
    final auth = FakeAuthRepository(signedInAs: FakeAuthRepository.userIdForEmail)..needsPassword = true;
    await pumpRouted(tester, auth: auth, settle: false);
    await tester.tap(find.byTooltip('Back'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(auth.currentUserId, isNull);
    expect(find.text('Create an account'), findsOneWidget);
  });

  testWidgets('signing in with the right password opens the app; a wrong one does not', (tester) async {
    final auth = FakeAuthRepository()..password = _good;
    await pumpRouted(tester, auth: auth);
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    await tester.enterText(_box('email'), ' Kat@Example.test');
    await tester.enterText(_box('password'), 'not this one');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text("That email and password don't match. Try again, or tap Forgot your password."), findsOneWidget);
    await tester.enterText(_box('password'), _good);
    await tester.ensureVisible(find.text('Sign in'));
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Your duos'), findsOneWidget);
  });

  testWidgets('a forgotten password: a code, then a new password, then the app', (tester) async {
    final auth = FakeAuthRepository()..password = 'the old one';
    await pumpRouted(tester, auth: auth);
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Forgot your password?'));
    await tester.pumpAndSettle();
    await _confirmEmail(tester);
    expect(auth.codesForExistingOnly, ['kat@example.test'], reason: 'it never makes a new account');
    expect(find.bySemanticsLabel('Set a password'), findsOneWidget);
    await _choose(tester, _good);
    expect(auth.password, _good);
    expect(find.text('Your duos'), findsOneWidget);
  });

  testWidgets('the eye button shows and hides the password', (tester) async {
    await pumpRouted(tester, auth: FakeAuthRepository());
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    bool hidden() => tester.widget<EditableText>(_box('password')).obscureText;
    expect(hidden(), isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(hidden(), isFalse);
    await tester.tap(find.byTooltip('Hide password'));
    await tester.pump();
    expect(hidden(), isTrue);
  });

  testWidgets('password managers can fill the email and password', (tester) async {
    await pumpRouted(tester, auth: FakeAuthRepository());
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(_box('email')).autofillHints, contains(AutofillHints.username));
    expect(tester.widget<EditableText>(_box('password')).autofillHints, [AutofillHints.password]);
  });
}
