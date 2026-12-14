import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/failure.dart';
import '../../../core/telemetry/analytics.dart';
import '../data/profile_repository.dart';
import '../domain/profile.dart';

part 'profile_setup_controller.g.dart';

/// Age in whole years on [today].
int ageOn(DateTime birthdate, DateTime today) {
  var age = today.year - birthdate.year;
  if (today.month < birthdate.month || (today.month == birthdate.month && today.day < birthdate.day)) age--;
  return age;
}

/// Checks the draft before sending it. The server checks everything again.
Failure? validateDraft({
  required String firstName,
  required DateTime? birthdate,
  required int ageMin,
  required int ageMax,
  required DateTime today,
}) {
  final name = firstName.trim();
  if (name.isEmpty || name.length > 40) return const ValidationFailure(ProfileField.firstName);
  if (birthdate == null || birthdate.isAfter(today)) return const ValidationFailure(ProfileField.birthday);
  if (ageOn(birthdate, today) < 18) return const ValidationFailure(ProfileField.under18);
  if (ageMin < 18 || ageMax > 99 || ageMax < ageMin) return const ValidationFailure(ProfileField.ageRange);
  return null;
}

@riverpod
class ProfileSetupController extends _$ProfileSetupController {
  @override
  FutureOr<void> build() {}

  /// Saves the profile. On success the profile provider refreshes and the router moves on.
  Future<void> save(ProfileDraft draft) async {
    state = const AsyncLoading();
    try {
      await ref.read(profileRepositoryProvider).completeProfile(draft);
      ref.read(analyticsProvider).track(AnalyticsEvent.profileCompleted);
      if (!ref.mounted) return;
      state = const AsyncData(null);
      ref.invalidate(myProfileProvider);
    } on Failure catch (failure, stack) {
      if (!ref.mounted) return;
      state = AsyncError(failure, stack);
    }
  }

  void showFailure(Failure failure) => state = AsyncError(failure, StackTrace.current);
}
