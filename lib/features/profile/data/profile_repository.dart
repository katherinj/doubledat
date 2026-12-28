import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../../../core/telemetry/error_reporter.dart';
import '../../auth/data/auth_repository.dart';
import '../../location/data/discovery_settings_repository.dart' show roundCoordinate;
import '../domain/profile.dart';
import '../domain/profile_answers.dart';

part 'profile_repository.g.dart';

abstract interface class ProfileRepository {
  /// The signed-in user's profile, or null if they haven't set one up.
  Future<Profile?> fetchMyProfile();

  /// Creates the caller's profile with every sign-up answer, through `set_up_profile`.
  Future<Profile> setUpProfile(ProfileAnswers answers);

  /// Edits the caller's profile through `edit_profile`. The birthdate never changes, and the location only when
  /// [ProfileAnswers.coordinates] is set.
  Future<Profile> editProfile(ProfileAnswers answers);
}

class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<Profile?> fetchMyProfile() => _guard(() async {
    if (_client.auth.currentUser == null) throw const NotSignedInFailure();
    final rows = await _client.rpc<List<dynamic>>('my_profile');
    return switch (rows) {
      [final Map<dynamic, dynamic> row, ...] => Profile.fromJson(Map<String, Object?>.from(row)),
      _ => null,
    };
  });

  @override
  Future<Profile> setUpProfile(ProfileAnswers answers) => _guard(() async {
    final birthdate = answers.birthdate;
    if (birthdate == null) throw const ValidationFailure(ProfileField.birthday);
    final row = await _client.rpc<Map<String, dynamic>>(
      'set_up_profile',
      params: {
        ...answerParams(answers),
        'p_birthdate': _isoDate(birthdate),
        'p_max_distance_miles': answers.maxDistanceMiles,
      },
    );
    return Profile.fromJson(row);
  });

  @override
  Future<Profile> editProfile(ProfileAnswers answers) => _guard(() async {
    final bio = answers.bio.trim();
    final row = await _client.rpc<Map<String, dynamic>>(
      'edit_profile',
      params: {...answerParams(answers), 'p_pronouns': answers.pronouns, 'p_bio': bio.isEmpty ? null : bio},
    );
    return Profile.fromJson(row);
  });

  static String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on Failure {
      rethrow;
    } on PostgrestException catch (e) {
      throw mapProfileException(e);
    } on SocketException {
      throw const NetworkFailure();
    } on AuthException {
      throw const NotSignedInFailure();
    }
  }
}

/// The parameters `set_up_profile` and `edit_profile` share. Exposed for tests.
Map<String, Object?> answerParams(ProfileAnswers a) => {
  'p_first_name': a.firstName.trim(),
  'p_gender_identity': a.genderIdentity,
  'p_show_gender': a.showGender,
  'p_height_cm': a.heightCm,
  'p_city': a.city.trim(),
  'p_latitude': switch (a.coordinates) {
    final c? => roundCoordinate(c.latitude),
    null => null,
  },
  'p_longitude': switch (a.coordinates) {
    final c? => roundCoordinate(c.longitude),
    null => null,
  },
  for (final topic in LifestyleTopic.values) 'p_${topic.name}': a.lifestyle[topic],
  'p_interests': a.interests,
  'p_prompts': [for (final prompt in a.prompts) prompt.toJson()],
  'p_interested_in': a.interestedIn,
  'p_age_min': a.ageMin,
  'p_age_max': a.ageMax,
  'p_look_farther': a.lookFarther,
  'p_looking_for': a.lookingFor,
};

/// Converts a `set_up_profile` or `edit_profile` error into a typed failure. The messages are the guard
/// messages raised in supabase/migrations/20261213000000_profiles_foundation.sql, 20261220000000_profile_edit.sql,
/// 20261225000000_text_filter.sql and 20270102000000_profile_details.sql.
Failure mapProfileException(PostgrestException e) {
  // From 20261222000000_device_attestation.sql: a new profile needs a passed device check.
  if (e.code == '42501' && e.message == 'device not verified') return const DeviceNotVerifiedFailure();
  if (e.code == '42501') return const NotSignedInFailure();
  if (e.message == 'location changed too recently') return const LocationFailure(LocationProblem.tooSoon);
  if (e.code == '54000') return const TooManyRequestsFailure();
  if (e.code != '22023') return unexpected(e);
  return switch (e.message) {
    'you must be 18 or older' => const ValidationFailure(ProfileField.under18),
    'birthdate is invalid' => const ValidationFailure(ProfileField.birthday),
    'first name must be 1 to 40 characters' => const ValidationFailure(ProfileField.firstName),
    'age range must be within 18 to 99' => const ValidationFailure(ProfileField.ageRange),
    'each list allows up to 10 labels of 1 to 40 characters' => const ValidationFailure(ProfileField.labels),
    'bio must be 300 characters or fewer' => const ValidationFailure(ProfileField.bio),
    "first name has a word that isn't allowed" => const ValidationFailure(ProfileField.firstName, wordNotAllowed: true),
    "bio has a word that isn't allowed" => const ValidationFailure(ProfileField.bio, wordNotAllowed: true),
    "a label has a word that isn't allowed" => const ValidationFailure(ProfileField.labels, wordNotAllowed: true),
    'city must be 1 to 80 characters' => const ValidationFailure(ProfileField.city),
    "city has a word that isn't allowed" => const ValidationFailure(ProfileField.city, wordNotAllowed: true),
    'height must be 91 to 241 cm' => const ValidationFailure(ProfileField.height),
    'choose how you identify' => const ValidationFailure(ProfileField.gender),
    'choose who you want to meet' => const ValidationFailure(ProfileField.meet),
    'choose what you are looking for' => const ValidationFailure(ProfileField.lookingFor),
    'pick up to 5 different interests' => const ValidationFailure(ProfileField.interests),
    'answer 1 to 3 different prompts in up to 150 characters' => const ValidationFailure(ProfileField.prompts),
    "a prompt answer has a word that isn't allowed" => const ValidationFailure(
      ProfileField.prompts,
      wordNotAllowed: true,
    ),
    'birthdate cannot be changed' => const ValidationFailure(ProfileField.birthday),
    _ => unexpected(e),
  };
}

@Riverpod(keepAlive: true)
ProfileRepository profileRepository(Ref ref) => SupabaseProfileRepository(Supabase.instance.client);

/// The signed-in user's profile: null when signed out or not set up yet.
@riverpod
Future<Profile?> myProfile(Ref ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId == null) return null;
  return ref.watch(profileRepositoryProvider).fetchMyProfile();
}
