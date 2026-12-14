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

  /// Creates or updates the caller's profile through `complete_profile`.
  Future<Profile> completeProfile(ProfileDraft draft);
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

/// Converts a `complete_profile` error into a typed failure. The messages are the
/// guard messages raised in supabase/migrations/20261213000000_profiles_foundation.sql.
Failure mapProfileException(PostgrestException e) {
  if (e.code == '42501') return const NotSignedInFailure();
  if (e.code != '22023') return unexpected(e);
  return switch (e.message) {
    'you must be 18 or older' => const ValidationFailure(ProfileField.under18),
    'birthdate is invalid' => const ValidationFailure(ProfileField.birthday),
    'first name must be 1 to 40 characters' => const ValidationFailure(ProfileField.firstName),
    'age range must be within 18 to 99' => const ValidationFailure(ProfileField.ageRange),
    'each list allows up to 10 labels of 1 to 40 characters' => const ValidationFailure(ProfileField.labels),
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
