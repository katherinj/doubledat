import 'package:double_dat/core/router/app_redirect.dart';
import 'package:double_dat/core/router/routes.dart';
import 'package:double_dat/features/profile/domain/profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const profile = Profile(id: 'u1', firstName: 'Kat');
  const signedIn = AsyncData<String?>('u1');
  const signedOut = AsyncData<String?>(null);

  String? redirect(AsyncValue<String?> user, AsyncValue<Profile?> p, String at) =>
      appRedirect(userId: user, profile: p, location: at, openingBeatDone: true, needsPassword: false);

  test('shows the loading screen while sign-in state is unknown', () {
    expect(redirect(const AsyncLoading(), const AsyncLoading(), Routes.welcome), Routes.loading);
  });

  test('sends signed-out people to welcome', () {
    expect(redirect(signedOut, const AsyncData(null), Routes.loading), Routes.welcome);
    expect(redirect(signedOut, const AsyncData(null), Routes.me), Routes.welcome);
  });

  test('lets signed-out people stay on welcome or sign-in', () {
    expect(redirect(signedOut, const AsyncData(null), Routes.welcome), isNull);
    expect(redirect(signedOut, const AsyncData(null), Routes.signIn), isNull);
  });

  test('people without a password choose one before anything else', () {
    for (final (person, at) in [(null, Routes.createAccount), (profile, Routes.duos)]) {
      expect(
        appRedirect(
          userId: signedIn,
          profile: AsyncData(person),
          location: at,
          openingBeatDone: true,
          needsPassword: true,
        ),
        Routes.setPassword,
      );
    }
    expect(redirect(signedIn, const AsyncData(null), Routes.setPassword), Routes.profileSetup);
    expect(redirect(signedIn, const AsyncData(profile), Routes.setPassword), Routes.duos);
  });

  test('sends signed-in people without a profile to profile setup', () {
    expect(redirect(signedIn, const AsyncData(null), Routes.signIn), Routes.profileSetup);
    expect(redirect(signedIn, const AsyncData(null), Routes.profileSetup), isNull);
  });

  test('sends signed-in people with a profile from onboarding to Your duos', () {
    expect(redirect(signedIn, const AsyncData(profile), Routes.profileSetup), Routes.duos);
    expect(redirect(signedIn, const AsyncData(profile), Routes.welcome), Routes.duos);
    expect(redirect(signedIn, const AsyncData(profile), Routes.loading), Routes.duos);
  });

  test('lets signed-in people with a profile move around the app', () {
    for (final at in [Routes.duos, Routes.me, Routes.makeDuo, Routes.background, Routes.join]) {
      expect(redirect(signedIn, const AsyncData(profile), at), isNull, reason: at);
    }
  });

  test('lets signed-out people open the join screen to save a friend\'s code', () {
    expect(redirect(signedOut, const AsyncData(null), Routes.join), isNull);
    expect(redirect(signedOut, const AsyncData(null), Routes.duos), Routes.welcome);
  });

  test('a code saved before sign-up opens the join screen once the profile exists', () {
    String? withCode(String at) => appRedirect(
      userId: signedIn,
      profile: const AsyncData(profile),
      location: at,
      openingBeatDone: true,
      needsPassword: false,
      pendingInviteCode: 'XO482913',
    );
    expect(withCode(Routes.profileSetup), Routes.join);
    expect(withCode(Routes.join), isNull);
    // Still finishing the profile: the code waits.
    expect(
      appRedirect(
        userId: signedIn,
        profile: const AsyncData(null),
        location: Routes.signIn,
        openingBeatDone: true,
        needsPassword: false,
        pendingInviteCode: 'X',
      ),
      Routes.profileSetup,
    );
  });

  test('waits on the loading screen while the profile loads or after it fails', () {
    expect(redirect(signedIn, const AsyncLoading(), Routes.signIn), Routes.loading);
    expect(redirect(signedIn, AsyncError(Exception('x'), StackTrace.empty), Routes.me), Routes.loading);
  });

  test('the splash stays until its first heartbeat ends, whoever is signed in', () {
    for (final user in const [AsyncData<String?>(null), AsyncData<String?>('u1'), AsyncLoading<String?>()]) {
      expect(
        appRedirect(
          userId: user,
          profile: const AsyncData(null),
          location: Routes.welcome,
          openingBeatDone: false,
          needsPassword: false,
        ),
        Routes.loading,
      );
    }
  });
}
