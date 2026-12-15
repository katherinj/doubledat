import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../../../core/telemetry/error_reporter.dart';

part 'auth_repository.g.dart';

/// Email-code sign-in. Apple and Google sign-in come later (they need developer accounts).
abstract interface class AuthRepository {
  String? get currentUserId;

  /// The signed-in person's email, used to send a fresh code before sensitive actions.
  String? get currentEmail;

  /// Emits the signed-in user's id, or null when signed out.
  Stream<String?> userIdChanges();

  /// Sends a 6-digit code to [email]. Creates the account on first use.
  Future<void> sendCode(String email);

  Future<void> verifyCode({required String email, required String code});

  Future<void> signOut();
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._auth);

  final GoTrueClient _auth;

  @override
  String? get currentUserId => _auth.currentUser?.id;

  @override
  String? get currentEmail => _auth.currentUser?.email;

  @override
  Stream<String?> userIdChanges() => _auth.onAuthStateChange.map((state) => state.session?.user.id);

  @override
  Future<void> sendCode(String email) => _guard(() => _auth.signInWithOtp(email: email, shouldCreateUser: true));

  @override
  Future<void> verifyCode({required String email, required String code}) =>
      _guard(() => _auth.verifyOTP(email: email, token: code, type: OtpType.email), isVerify: true);

  @override
  Future<void> signOut() => _guard(_auth.signOut);

  Future<void> _guard(Future<Object?> Function() call, {bool isVerify = false}) async {
    try {
      await call();
    } on AuthRetryableFetchException {
      throw const NetworkFailure();
    } on SocketException {
      throw const NetworkFailure();
    } on AuthException catch (e) {
      throw mapAuthException(e, isVerify: isVerify);
    }
  }
}

/// Converts an auth error into a typed failure. Exposed for tests.
Failure mapAuthException(AuthException e, {required bool isVerify}) {
  final code = e.code;
  if (code == ErrorCode.overRequestRateLimit.code ||
      code == ErrorCode.overEmailSendRateLimit.code ||
      e.statusCode == '429') {
    return const TooManyRequestsFailure();
  }
  if (isVerify && (code == ErrorCode.otpExpired.code || e.statusCode == '403' || e.statusCode == '400')) {
    return const InvalidCodeFailure();
  }
  return unexpected(e);
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) => SupabaseAuthRepository(Supabase.instance.client.auth);

/// The signed-in user's id; null when signed out.
@Riverpod(keepAlive: true)
Stream<String?> currentUserId(Ref ref) async* {
  final repository = ref.watch(authRepositoryProvider);
  yield repository.currentUserId;
  yield* repository.userIdChanges();
}
