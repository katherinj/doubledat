import 'dart:convert';
import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../../../core/telemetry/error_reporter.dart';

part 'account_repository.g.dart';

/// Delete my account and download my data (DD-TDD-001 section 12, FR-11).
abstract interface class AccountRepository {
  /// Deletes the signed-in account (`request_account_deletion`). Needs a sign-in within the last 10 minutes.
  Future<void> deleteAccount();

  /// Everything stored about the signed-in person, as indented JSON (`export_my_data`).
  Future<String> exportData();
}

class SupabaseAccountRepository implements AccountRepository {
  SupabaseAccountRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> deleteAccount() => _guard(() => _client.rpc<void>('request_account_deletion'));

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

/// Converts an account RPC error into a typed failure. The messages are the guard messages raised in
/// supabase/migrations/20261216000000_account_deletion.sql.
Failure mapAccountException(PostgrestException e) => switch ((e.code, e.message)) {
  ('42501', 'recent sign-in required') => const AccountFailure(AccountProblem.reauthRequired),
  ('42501', _) => const NotSignedInFailure(),
  ('54000', _) => const AccountFailure(AccountProblem.dailyExportLimit),
  _ => unexpected(e),
};

@Riverpod(keepAlive: true)
AccountRepository accountRepository(Ref ref) => SupabaseAccountRepository(Supabase.instance.client);
