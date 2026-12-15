import 'package:double_dat/app.dart';
import 'package:double_dat/features/profile/domain/profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_app.dart';

Future<void> _pumpApp(WidgetTester tester, FakeAuthRepository auth, FakeProfileRepository profiles) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: fakeOverrides(auth: auth, profiles: profiles),
      child: const DoubleDatApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a signed-out person lands on Welcome', (tester) async {
    holdStill(tester);
    await _pumpApp(tester, FakeAuthRepository(), FakeProfileRepository());
    expect(find.text('Better dates come in pairs'), findsOneWidget);
  });

  testWidgets('a signed-in person without a profile lands on profile setup', (tester) async {
    await _pumpApp(tester, FakeAuthRepository(signedInAs: 'u1'), FakeProfileRepository());
    expect(find.text('Your profile'), findsOneWidget);
  });

  testWidgets('a signed-in person with a profile lands on Your duos', (tester) async {
    await _pumpApp(
      tester,
      FakeAuthRepository(signedInAs: 'u1'),
      FakeProfileRepository(
        profile: const Profile(id: 'u1', firstName: 'Kat'),
      ),
    );
    expect(find.text('Your duos'), findsOneWidget);
    await tester.tap(find.text('Me'));
    await tester.pumpAndSettle();
    expect(find.text('Kat'), findsOneWidget);
  });

  testWidgets('sign in with a code, then land on profile setup', (tester) async {
    holdStill(tester);
    final auth = FakeAuthRepository();
    await _pumpApp(tester, auth, FakeProfileRepository());
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'kat@example.test');
    await tester.tap(find.text('Send my code'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), FakeAuthRepository.validCode);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Your profile'), findsOneWidget);
  });

  testWidgets('signing out returns to Welcome', (tester) async {
    holdStill(tester);
    final auth = FakeAuthRepository(signedInAs: 'u1');
    await _pumpApp(
      tester,
      auth,
      FakeProfileRepository(
        profile: const Profile(id: 'u1', firstName: 'Kat'),
      ),
    );
    await tester.tap(find.text('Me'));
    await tester.pumpAndSettle();
    // Sign out is last on Me: scroll to the end so it clears the tab bar.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Better dates come in pairs'), findsOneWidget);
  });
}
