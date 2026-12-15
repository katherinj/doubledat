import 'dart:io';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
import '../../../core/errors/failure.dart';
import '../../../core/telemetry/error_reporter.dart';

part 'attestation_repository.g.dart';

/// Proves to the server that this is a genuine copy of the app on a real device, through the attest-device Edge
/// Function (DD-TDD-001 sections 7 and 10). The server needs this before a new profile can be made.
abstract interface class AttestationRepository {
  /// Throws [DeviceNotVerifiedFailure] when the device fails the check, [TooManyRequestsFailure] after too many
  /// tries, or [NetworkFailure].
  Future<void> attest();
}

/// Gets a fresh one-time App Check token. Null when App Check couldn't make one.
typedef AppCheckTokenSource = Future<String?> Function();

class SupabaseAttestationRepository implements AttestationRepository {
  SupabaseAttestationRepository(this._client, this._token);

  final SupabaseClient _client;
  final AppCheckTokenSource _token;

  static const functionName = 'attest-device';
  static const appCheckHeader = 'X-Firebase-AppCheck';

  @override
  Future<void> attest() async {
    try {
      final token = await _token();
      if (token == null || token.isEmpty) throw const DeviceNotVerifiedFailure();
      await _client.functions.invoke(functionName, headers: {appCheckHeader: token});
    } on Failure {
      rethrow;
    } on FunctionException catch (e) {
      throw mapAttestationStatus(e.status, e);
    } on FirebaseException {
      // App Check refused to make a token: an emulator, a modified app or no Play services.
      throw const DeviceNotVerifiedFailure();
    } on SocketException {
      throw const NetworkFailure();
    }
  }
}

/// Converts an attest-device error status into a typed failure. The statuses are the ones in
/// supabase/functions/attest-device/attest.ts.
Failure mapAttestationStatus(int status, Object error) => switch (status) {
  401 => const NotSignedInFailure(),
  403 => const DeviceNotVerifiedFailure(),
  429 => const TooManyRequestsFailure(),
  _ => unexpected(error),
};

/// Used when Firebase isn't configured (local builds): nothing to prove, and the server decides whether a
/// profile may be made without it.
class SkippedAttestationRepository implements AttestationRepository {
  const SkippedAttestationRepository();

  @override
  Future<void> attest() async {}
}

@Riverpod(keepAlive: true)
AttestationRepository attestationRepository(Ref ref) => Env.deviceCheckOn
    ? SupabaseAttestationRepository(Supabase.instance.client, FirebaseAppCheck.instance.getLimitedUseToken)
    : const SkippedAttestationRepository();
