import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/profile/domain/profile.dart';
import 'routes.dart';

/// Where the app should be, given the auth and profile state. Pure, so it is unit tested.
/// Returns null when [location] is already right.
String? appRedirect({
  required AsyncValue<String?> userId,
  required AsyncValue<Profile?> profile,
  required String location,
}) {
  final target = switch ((userId, profile)) {
    (AsyncLoading(), _) => Routes.loading,
    (AsyncError(), _) => Routes.welcome,
    (AsyncData(value: null), _) => Routes.signedOutOnly.contains(location) ? location : Routes.welcome,
    (AsyncData(), AsyncData(value: null)) => Routes.profileSetup,
    (AsyncData(), AsyncData()) => location == Routes.me ? location : Routes.me,
    // Profile still loading or failed: the loading screen shows progress or a retry.
    (AsyncData(), _) => Routes.loading,
  };
  return target == location ? null : target;
}
