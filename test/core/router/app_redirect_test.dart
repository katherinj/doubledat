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
      appRedirect(userId: user, profile: p, location: at);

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

  test('sends signed-in people without a profile to profile setup', () {
    expect(redirect(signedIn, const AsyncData(null), Routes.signIn), Routes.profileSetup);
    expect(redirect(signedIn, const AsyncData(null), Routes.profileSetup), isNull);
  });

  test('sends signed-in people with a profile to Me', () {
    expect(redirect(signedIn, const AsyncData(profile), Routes.profileSetup), Routes.me);
    expect(redirect(signedIn, const AsyncData(profile), Routes.welcome), Routes.me);
    expect(redirect(signedIn, const AsyncData(profile), Routes.me), isNull);
  });

  test('waits on the loading screen while the profile loads or after it fails', () {
    expect(redirect(signedIn, const AsyncLoading(), Routes.signIn), Routes.loading);
    expect(redirect(signedIn, AsyncError(Exception('x'), StackTrace.empty), Routes.me), Routes.loading);
  });
}
