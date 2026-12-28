import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/failure.dart';
import '../../location/data/city_lookup.dart';
import '../../location/data/discovery_settings_repository.dart';
import '../data/profile_repository.dart';
import '../domain/profile_answers.dart';
import '../domain/profile_checks.dart';

part 'edit_profile_controller.g.dart';

/// Edit profile (from Me): saves through `edit_profile`. Data(true) means saved.
@riverpod
class EditProfileController extends _$EditProfileController {
  @override
  FutureOr<bool> build() => false;

  /// [savedCity] is the city before editing: only a different one is looked up and moves my location.
  Future<void> save(ProfileAnswers answers, {required String savedCity, required DateTime today}) async {
    final wrong = checkEdit(answers, today: today);
    if (wrong != null) {
      state = AsyncError(wrong, StackTrace.current);
      return;
    }
    state = const AsyncLoading();
    try {
      var edit = answers.copyWith(city: answers.city.trim());
      if (edit.city == savedCity) {
        edit = edit.copyWith(coordinates: null);
      } else if (edit.coordinates == null) {
        final place = await ref.read(cityLookupProvider).find(edit.city);
        edit = edit.copyWith(city: place.name, coordinates: place.coordinates);
      }
      if (!ref.mounted) return;
      await ref.read(profileRepositoryProvider).editProfile(edit);
      if (!ref.mounted) return;
      ref
        ..invalidate(myProfileProvider)
        ..invalidate(discoverySettingsProvider);
      state = const AsyncData(true);
    } on Failure catch (failure, stack) {
      if (ref.mounted) state = AsyncError(failure, stack);
    }
  }
}
