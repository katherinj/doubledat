import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/features/auth/presentation/sign_in_screen.dart';
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets('starts on the email step', (tester) async {
    await pumpScreen(tester, const SignInScreen());
    expect(find.text("What's your email?"), findsOneWidget);
    expect(find.text('Send my code'), findsOneWidget);
  });

  testWidgets('an invalid email shows a friendly error and sends nothing', (tester) async {
    final auth = FakeAuthRepository();
    await pumpScreen(tester, const SignInScreen(), auth: auth);
    await tester.enterText(find.byType(EditableText), 'not-an-email');
    await tester.tap(find.text('Send my code'));
    await tester.pump();
    expect(find.text('Enter an email like name@example.com.'), findsOneWidget);
    expect(auth.sentCodesTo, isEmpty);
  });

  testWidgets('a valid email sends a code and moves to the code step', (tester) async {
    final auth = FakeAuthRepository();
    await pumpScreen(tester, const SignInScreen(), auth: auth);
    await tester.enterText(find.byType(EditableText), '  Kat@Example.test ');
    await tester.tap(find.text('Send my code'));
    await tester.pumpAndSettle();
    expect(auth.sentCodesTo, ['kat@example.test']);
    expect(find.text('Check your email'), findsOneWidget);
    expect(find.text('Enter the 6-digit code we sent to kat@example.test.'), findsOneWidget);
  });

  testWidgets('a network failure shows the connection message', (tester) async {
    final auth = FakeAuthRepository()..nextFailure = const NetworkFailure();
    await pumpScreen(tester, const SignInScreen(), auth: auth);
    await tester.enterText(find.byType(EditableText), 'kat@example.test');
    await tester.tap(find.text('Send my code'));
    await tester.pumpAndSettle();
    expect(find.text("We couldn't reach Double Dat. Check your connection and try again."), findsOneWidget);
    expect(find.text("What's your email?"), findsOneWidget);
  });

  testWidgets('a wrong code shows the invalid-code message', (tester) async {
    final auth = FakeAuthRepository();
    await pumpScreen(tester, const SignInScreen(), auth: auth);
    await tester.enterText(find.byType(EditableText), 'kat@example.test');
    await tester.tap(find.text('Send my code'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '000000');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text("That code didn't work. Check it or send a new one."), findsOneWidget);
  });

  testWidgets('the code field accepts digits only, up to 6', (tester) async {
    await pumpScreen(tester, const SignInScreen());
    await tester.enterText(find.byType(EditableText), 'kat@example.test');
    await tester.tap(find.text('Send my code'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '12ab345678');
    await tester.pump();
    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.controller.text, '123456');
    expect(field.inputFormatters, contains(isA<FilteringTextInputFormatter>()));
  });

  testWidgets('a correct code signs the person in', (tester) async {
    final auth = FakeAuthRepository();
    await pumpScreen(tester, const SignInScreen(), auth: auth);
    await tester.enterText(find.byType(EditableText), 'kat@example.test');
    await tester.tap(find.text('Send my code'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), FakeAuthRepository.validCode);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(auth.currentUserId, FakeAuthRepository.userIdForEmail);
  });

  testWidgets('"Use a different email" goes back to the email step', (tester) async {
    await pumpScreen(tester, const SignInScreen());
    await tester.enterText(find.byType(EditableText), 'kat@example.test');
    await tester.tap(find.text('Send my code'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use a different email'));
    await tester.pumpAndSettle();
    expect(find.text("What's your email?"), findsOneWidget);
  });
}
