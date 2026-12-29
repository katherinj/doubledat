import 'package:double_dat/app.dart';
import 'package:double_dat/core/theme/dd_motion.dart';
import 'package:double_dat/features/profile/domain/profile.dart';
import 'package:double_dat/features/profile/presentation/loading_screen.dart';
import 'package:double_dat/features/welcome/presentation/welcome_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_app.dart';

Future<void> _pumpApp(WidgetTester tester, FakeAuthRepository auth, FakeProfileRepository profiles) async {
  // Welcome's sparkles never stop moving, so a test that lands there couldn't settle.
  holdStill(tester);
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
    await _pumpApp(tester, FakeAuthRepository(), FakeProfileRepository());
    expect(find.text('Create an account'), findsOneWidget);
  });

  testWidgets('opening the app shows one full heartbeat, even when nothing needs loading', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: fakeOverrides(auth: FakeAuthRepository(), profiles: FakeProfileRepository()),
        child: const DoubleDatApp(),
      ),
    );
    await tester.pump();
    await tester.pump(DdMotion.heartbeat - const Duration(milliseconds: 50));
    expect(find.byType(LoadingScreen), findsOneWidget);
    expect(find.text('Create an account'), findsNothing);

    // Then the splash fades into Welcome: halfway through, both are on screen and Welcome is see-through.
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();
    await tester.pump(DdMotion.screenFade ~/ 2);
    expect(find.byType(LoadingScreen), findsOneWidget);
    final fade = tester.widget<FadeTransition>(
      find.ancestor(of: find.byType(WelcomeScreen), matching: find.byType(FadeTransition)).first,
    );
    expect(fade.opacity.value, inExclusiveRange(0, 1));
    expect(tester.getTopLeft(find.byType(WelcomeScreen)), Offset.zero, reason: 'it does not slide');

    await tester.pump(DdMotion.screenFade);
    await tester.pump();
    expect(find.byType(LoadingScreen), findsNothing);
    expect(find.text('Create an account'), findsOneWidget);
  });

  testWidgets('with Reduce Motion on, opening the app does not wait for a heartbeat', (tester) async {
    holdStill(tester);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: fakeOverrides(auth: FakeAuthRepository(), profiles: FakeProfileRepository()),
        child: const DoubleDatApp(),
      ),
    );
    for (var i = 0; i < 3; i++) {
      await tester.pump();
    }
    expect(find.text('Create an account'), findsOneWidget);
  });

  testWidgets('a signed-in person without a profile lands on profile setup', (tester) async {
    await _pumpApp(tester, FakeAuthRepository(signedInAs: 'u1'), FakeProfileRepository());
    expect(find.bySemanticsLabel('Tell us about you'), findsOneWidget);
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

  testWidgets('status bar icons are light on blue screens and dark again on white ones', (tester) async {
    final auth = FakeAuthRepository();
    await _pumpApp(
      tester,
      auth,
      FakeProfileRepository(
        profile: const Profile(id: 'u1', firstName: 'Kat'),
      ),
    );
    expect(SystemChrome.latestStyle, SystemUiOverlayStyle.light);
    await auth.verifyCode(email: 'kat@example.test', code: FakeAuthRepository.validCode);
    await tester.pumpAndSettle();
    expect(find.text('Your duos'), findsOneWidget);
    expect(SystemChrome.latestStyle, SystemUiOverlayStyle.dark);
  });

  testWidgets('sign in with a code, then land on profile setup', (tester) async {
    final auth = FakeAuthRepository();
    await _pumpApp(tester, auth, FakeProfileRepository());
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'kat@example.test');
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), FakeAuthRepository.validCode);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Tell us about you'), findsOneWidget);
  });

  testWidgets('signing out returns to Welcome', (tester) async {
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
    expect(find.text('Create an account'), findsOneWidget);
  });
}
