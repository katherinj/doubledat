import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/profile/domain/profile.dart';
import 'routes.dart';

/// Where the app should be, given the auth and profile state. Pure, so it is unit tested.
/// Until [openingBeatDone], the splash stays up. A signed-in person who [needsPassword] chooses one before anything
/// else. [pendingInviteCode] is a friend's code saved before sign-up; once the profile exists the join screen uses it. Returns null when [location] is already right.
String? appRedirect({
  required AsyncValue<String?> userId,
  required AsyncValue<Profile?> profile,
  required String location,
  required bool openingBeatDone,
  required bool needsPassword,
  String? pendingInviteCode,
}) {
  final target = switch ((userId, profile)) {
    _ when !openingBeatDone => Routes.loading,
    (AsyncLoading(), _) => Routes.loading,
    (AsyncError(), _) => Routes.welcome,
    (AsyncData(value: null), _) =>
      Routes.signedOutOnly.contains(location) || Routes.open.contains(location) ? location : Routes.welcome,
    (AsyncData(), _) when needsPassword => Routes.setPassword,
    (AsyncData(), AsyncData(value: null)) => Routes.profileSetup,
    (AsyncData(), AsyncData()) when pendingInviteCode != null => Routes.join,
    (AsyncData(), AsyncData()) => Routes.onboarding.contains(location) ? Routes.duos : location,
    // Profile still loading or failed: the loading screen shows progress or a retry.
    (AsyncData(), _) => Routes.loading,
  };
  return target == location ? null : target;
}
