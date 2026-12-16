import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../../../core/telemetry/error_reporter.dart';
import '../domain/safety.dart';

part 'safety_repository.g.dart';

/// Report, block, unmatch and leave a duo (DD-TDD-001 section 7, FR-08).
abstract interface class SafetyRepository {
  /// Files a report (`report`), and blocks the reported people in the same transaction if [block] is set.
  Future<void> report(ReportTarget target, ReportReason reason, {String? details, bool block = false});

  /// Ends a match for all four people (`unmatch`).
  Future<void> unmatch(String matchId);

  /// Dissolves one of my duos for both of us (`leave_duo`).
  Future<void> leaveDuo(String duoId);
}

class SupabaseSafetyRepository implements SafetyRepository {
  SupabaseSafetyRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> report(ReportTarget target, ReportReason reason, {String? details, bool block = false}) => _guard(
    () => _client.rpc<String>(
      'report',
      params: {
        'p_target_type': target.type,
        'p_target_id': target.id,
        'p_reason': reason.wire,
        'p_details': details,
        'p_block': block,
      },
    ),
  );

  @override
  Future<void> unmatch(String matchId) => _guard(() => _client.rpc<void>('unmatch', params: {'p_match_id': matchId}));

  @override
  Future<void> leaveDuo(String duoId) => _guard(() => _client.rpc<void>('leave_duo', params: {'p_duo_id': duoId}));

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on Failure {
      rethrow;
    } on PostgrestException catch (e) {
      throw mapSafetyException(e);
    } on SocketException {
      throw const NetworkFailure();
    } on AuthException {
      throw const NotSignedInFailure();
    }
  }
}

/// Converts a safety RPC error into a typed failure. The messages are the guard messages raised in
/// supabase/migrations/20261213020000_discover_likes_matches.sql (unmatch), 20261215000000_safety.sql and
/// 20261223000000_moderation.sql.
Failure mapSafetyException(PostgrestException e) => switch ((e.code, e.message)) {
  ('54000', _) => const SafetyFailure(SafetyProblem.dailyLimit),
  ('42501', 'match not found' || 'duo not found') => const SafetyFailure(SafetyProblem.notFound),
  ('42501', _) => const NotSignedInFailure(),
  ('22023', 'duo not found' || 'person not found' || 'message not found') => const SafetyFailure(
    SafetyProblem.notFound,
  ),
  ('22023', _) => const SafetyFailure(SafetyProblem.invalidReport),
  _ => unexpected(e),
};

@Riverpod(keepAlive: true)
SafetyRepository safetyRepository(Ref ref) => SupabaseSafetyRepository(Supabase.instance.client);
