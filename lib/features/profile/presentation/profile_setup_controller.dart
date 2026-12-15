import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/failure.dart';
import '../../../core/telemetry/analytics.dart';
import '../../photos/data/photos_repository.dart';
import '../data/profile_repository.dart';
import '../domain/profile.dart';
import 'setup_photos_controller.dart';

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
  /// The profile row exists, so `profileCompleted` is not counted twice when only photos are retried.
  var _profileSaved = false;

  @override
  FutureOr<void> build() {}

  /// Saves the profile, then uploads the photos chosen on D02 in order. On success the profile provider
  /// refreshes and the router moves on. If a photo fails after the profile is saved, the screen stays so the
  /// person can retry the remaining photos or [finish] without them.
  Future<void> save(ProfileDraft draft) async {
    state = const AsyncLoading();
    try {
      await ref.read(profileRepositoryProvider).completeProfile(draft);
      if (!_profileSaved) ref.read(analyticsProvider).track(AnalyticsEvent.profileCompleted);
      _profileSaved = true;
    } on Failure catch (failure, stack) {
      if (!ref.mounted) return;
      state = AsyncError(failure, stack);
      return;
    }
    try {
      final photos = ref.read(setupPhotosControllerProvider.notifier);
      final upload = ref.read(photosRepositoryProvider);
      while (ref.mounted) {
        final jpeg = ref.read(setupPhotosControllerProvider).photos.firstOrNull;
        if (jpeg == null) break;
        await upload.addPhoto(jpeg);
        if (ref.mounted) photos.dropFirst();
      }
    } on Failure catch (failure, stack) {
      if (!ref.mounted) return;
      state = AsyncError(PhotosNotSavedFailure(failure), stack);
      return;
    }
    finish();
  }

  /// Leaves setup: the router moves on once the profile provider sees the saved profile.
  void finish() {
    if (!ref.mounted) return;
    state = const AsyncData(null);
    ref.invalidate(myProfileProvider);
  }

  void showFailure(Failure failure) => state = AsyncError(failure, StackTrace.current);
}

/// Checks an edit before sending it. The server checks everything again.
Failure? validateEdit({required String firstName, required int ageMin, required int ageMax}) {
  final name = firstName.trim();
  if (name.isEmpty || name.length > 40) return const ValidationFailure(ProfileField.firstName);
  if (ageMin < 18 || ageMax > 99 || ageMax < ageMin) return const ValidationFailure(ProfileField.ageRange);
  return null;
}

/// Edit profile (from Me): saves through `update_profile`. Data(true) means saved.
@riverpod
class EditProfileController extends _$EditProfileController {
  @override
  FutureOr<bool> build() => false;

  Future<void> save(ProfileEdit edit) async {
    state = const AsyncLoading();
    try {
      await ref.read(profileRepositoryProvider).updateProfile(edit);
      if (!ref.mounted) return;
      ref.invalidate(myProfileProvider);
      state = const AsyncData(true);
    } on Failure catch (failure, stack) {
      if (!ref.mounted) return;
      state = AsyncError(failure, stack);
    }
  }

  void showFailure(Failure failure) => state = AsyncError(failure, StackTrace.current);
}
