import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../../../core/telemetry/error_reporter.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/profile.dart';

part 'profile_repository.g.dart';

abstract interface class ProfileRepository {
  /// The signed-in user's profile, or null if they haven't set one up.
  Future<Profile?> fetchMyProfile();

  /// Creates the caller's profile through `complete_profile`.
  Future<Profile> completeProfile(ProfileDraft draft);

  /// Edits the caller's profile through `update_profile`. Birthdate, orientation and location never change.
  Future<Profile> updateProfile(ProfileEdit edit);
}

class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<Profile?> fetchMyProfile() => _guard(() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw const NotSignedInFailure();
    final row = await _client.from('profiles').select().eq('id', userId).maybeSingle();
    return row == null ? null : Profile.fromJson(row);
  });

  @override
  Future<Profile> completeProfile(ProfileDraft draft) => _guard(() async {
    final row = await _client.rpc<Map<String, dynamic>>(
      'complete_profile',
      params: {
        'p_first_name': draft.firstName,
        'p_birthdate': _isoDate(draft.birthdate),
        'p_pronouns': draft.pronouns,
        'p_gender_identity': draft.genderIdentity,
        'p_interested_in': draft.interestedIn,
        'p_age_min': draft.ageMin,
        'p_age_max': draft.ageMax,
        'p_bio': draft.bio,
      },
    );
    return Profile.fromJson(row);
  });

  @override
  Future<Profile> updateProfile(ProfileEdit edit) => _guard(() async {
    final row = await _client.rpc<Map<String, dynamic>>(
      'update_profile',
      params: {
        'p_first_name': edit.firstName,
        'p_pronouns': edit.pronouns,
        'p_gender_identity': edit.genderIdentity,
        'p_interested_in': edit.interestedIn,
        'p_age_min': edit.ageMin,
        'p_age_max': edit.ageMax,
        'p_bio': edit.bio,
      },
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

/// Converts a `complete_profile` or `update_profile` error into a typed failure. The messages are the guard
/// messages raised in supabase/migrations/20261213000000_profiles_foundation.sql, 20261220000000_profile_edit.sql and
/// 20261225000000_text_filter.sql.
Failure mapProfileException(PostgrestException e) {
  // From 20261222000000_device_attestation.sql: a new profile needs a passed device check.
  if (e.code == '42501' && e.message == 'device not verified') return const DeviceNotVerifiedFailure();
  if (e.code == '42501') return const NotSignedInFailure();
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
