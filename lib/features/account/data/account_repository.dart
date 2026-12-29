import 'dart:convert';
import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../../../core/telemetry/error_reporter.dart';
import '../domain/deletion_reason.dart';

part 'account_repository.g.dart';

/// Delete my account and download my data (DD-TDD-001 section 12, FR-11).
abstract interface class AccountRepository {
  /// Deletes the signed-in account (`request_account_deletion`). The [reason] and [comment] are optional and kept
  /// anonymously.
  Future<void> deleteAccount({DeletionReason? reason, String comment = ''});

  /// Everything stored about the signed-in person, as indented JSON (`export_my_data`).
  Future<String> exportData();
}

class SupabaseAccountRepository implements AccountRepository {
  SupabaseAccountRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> deleteAccount({DeletionReason? reason, String comment = ''}) => _guard(
    () => _client.rpc<void>('request_account_deletion', params: {'p_reason': reason?.wire, 'p_comment': comment}),
  );

  @override
  Future<String> exportData() => _guard(() async {
    final data = await _client.rpc<Map<String, dynamic>>('export_my_data');
    return const JsonEncoder.withIndent('  ').convert(data);
  });

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on Failure {
      rethrow;
    } on PostgrestException catch (e) {
      throw mapAccountException(e);
    } on SocketException {
      throw const NetworkFailure();
    } on AuthException {
      throw const NotSignedInFailure();
    }
  }
}

/// Converts an account RPC error into a typed failure.
Failure mapAccountException(PostgrestException e) => switch (e.code) {
  '42501' => const NotSignedInFailure(),
  '54000' => const AccountFailure(AccountProblem.dailyExportLimit),
  _ => unexpected(e),
};

@Riverpod(keepAlive: true)
AccountRepository accountRepository(Ref ref) => SupabaseAccountRepository(Supabase.instance.client);
