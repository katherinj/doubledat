import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/failure.dart';
import '../../../core/telemetry/analytics.dart';
import '../../attestation/data/attestation_repository.dart';
import '../../auth/data/auth_repository.dart';
import '../../location/data/city_lookup.dart';
import '../../photos/data/photos_repository.dart';
import '../data/profile_repository.dart';
import '../domain/profile_answers.dart';
import '../domain/profile_checks.dart';
import 'setup_photos_controller.dart';

part 'profile_setup_controller.freezed.dart';
part 'profile_setup_controller.g.dart';

@freezed
abstract class ProfileSetupState with _$ProfileSetupState {
  const factory ProfileSetupState({
    @Default(SetupStep.about) SetupStep step,

    /// The height ruler starts at 5 ft 6 in.
    @Default(ProfileAnswers(heightCm: 168)) ProfileAnswers answers,
    @Default(false) bool busy,

    /// The birthday someone already said is theirs, so going back doesn't ask again.
    DateTime? confirmedBirthdate,

    /// The profile exists and only photos are left, so the answers can't change here anymore.
    @Default(false) bool saved,
    Failure? failure,
  }) = _ProfileSetupState;
}

/// Setting up a profile, one step at a time. Answers stay on the phone until the last step saves them together.
@riverpod
class ProfileSetupController extends _$ProfileSetupController {
  @override
  ProfileSetupState build() {
    // Keeps the chosen photos while other steps show, and clears "add 2 photos" once one is added.
    ref.listen(setupPhotosControllerProvider, (_, _) {
      if (state.step == SetupStep.photos) state = state.copyWith(failure: null);
    });
    return const ProfileSetupState();
  }

  void update(ProfileAnswers Function(ProfileAnswers answers) change) {
    if (state.busy || state.saved) return;
    state = state.copyWith(answers: change(state.answers), failure: null);
  }

  /// To the step before, keeping every answer. From the first step, signs out to use another account.
  Future<void> back() async {
    if (state.busy || state.saved) return;
    if (state.step.index > 0) {
      state = state.copyWith(step: SetupStep.values[state.step.index - 1], failure: null);
      return;
    }
    try {
      await ref.read(authRepositoryProvider).signOut();
    } on Failure catch (failure) {
      if (ref.mounted) state = state.copyWith(failure: failure);
    }
  }

  /// The birthday to double-check before leaving the first step: valid, and not confirmed yet.
  DateTime? birthdayToConfirm({required DateTime today}) {
    final birthdate = state.answers.birthdate;
    if (state.step != SetupStep.about || birthdate == state.confirmedBirthdate) return null;
    return checkStep(state.step, state.answers, today: today, photos: 0) == null ? birthdate : null;
  }

  void confirmBirthday(DateTime birthdate) => state = state.copyWith(confirmedBirthdate: birthdate);

  /// Checks this step, then moves to the next one, or saves everything after the last.
  Future<void> next({required DateTime today}) async {
    if (state.busy) return;
    final failure = checkStep(
      state.step,
      state.answers,
      today: today,
      photos: ref.read(setupPhotosControllerProvider).photos.length,
    );
    // After the profile is saved, only the photos that didn't upload are left to retry.
    if (failure != null && !state.saved) {
      state = state.copyWith(failure: failure);
      return;
    }
    if (state.step == SetupStep.goal) return _save();
    if (state.step == SetupStep.location && !await _findCity()) return;
    state = state.copyWith(step: SetupStep.values[state.step.index + 1], failure: null);
  }

  /// Moves on without lifestyle answers.
  Future<void> skipLifestyle({required DateTime today}) {
    update((a) => a.copyWith(lifestyle: const {}));
    return next(today: today);
  }

  /// Looks up a typed city. False when it couldn't be found: the step shows why.
  Future<bool> _findCity() async {
    if (state.answers.coordinates != null) return true;
    state = state.copyWith(busy: true, failure: null);
    try {
      final place = await ref.read(cityLookupProvider).find(state.answers.city.trim());
      if (!ref.mounted) return false;
      state = state.copyWith(
        busy: false,
        answers: state.answers.copyWith(city: place.name, coordinates: place.coordinates),
      );
      return true;
    } on Failure catch (failure) {
      if (ref.mounted) state = state.copyWith(busy: false, failure: failure);
      return false;
    }
  }

  /// Saves the profile, then uploads the chosen photos in order. If a photo fails after the profile is saved, the
  /// screen stays so the person can retry the remaining photos or [finish] without them.
  Future<void> _save() async {
    state = state.copyWith(busy: true, failure: null);
    try {
      if (!state.saved) {
        await _attest();
        await ref.read(profileRepositoryProvider).setUpProfile(state.answers);
        ref.read(analyticsProvider).track(AnalyticsEvent.profileCompleted);
        if (!ref.mounted) return;
        state = state.copyWith(saved: true);
      }
    } on Failure catch (failure) {
      if (!ref.mounted) return;
      // Back to the question the server refused, if it was about one.
      final step = failure is ValidationFailure ? stepFor(failure.field) : null;
      state = state.copyWith(busy: false, failure: failure, step: step ?? state.step);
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
    } on Failure catch (failure) {
      if (ref.mounted) state = state.copyWith(busy: false, failure: PhotosNotSavedFailure(failure));
      return;
    }
    finish();
  }

  /// Proves this is a genuine device before the profile is made. The server decides whether that's required, so
  /// a failed check doesn't stop here: if it's required, `set_up_profile` refuses with [DeviceNotVerifiedFailure].
  /// A network failure stops here, because saving the profile would fail the same way.
  Future<void> _attest() async {
    try {
      await ref.read(attestationRepositoryProvider).attest();
    } on NetworkFailure {
      rethrow;
    } on Failure {
      return;
    }
  }

  /// Leaves setup: the router moves on once the profile provider sees the saved profile.
  void finish() {
    if (!ref.mounted) return;
    state = state.copyWith(busy: false, failure: null);
    ref.invalidate(myProfileProvider);
  }
}
