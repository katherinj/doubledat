import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../../../core/telemetry/error_reporter.dart';

part 'auth_repository.g.dart';

/// Accounts start with an emailed code, then sign in with a password. Apple and Google sign-in come later (they need developer accounts).
abstract interface class AuthRepository {
  String? get currentUserId;

  /// The signed-in person's email, used to send a fresh code before sensitive actions.
  String? get currentEmail;

  /// Emits the signed-in user's id, or null when signed out.
  Stream<String?> userIdChanges();

  /// Whether the signed-in person hasn't set a password yet.
  bool get needsPassword;

  /// Sends a 6-digit code to [email]. Creates the account on first use, unless [createAccount] is false: then an
  /// address without an account gets nothing, and this doesn't say so.
  Future<void> sendCode(String email, {bool createAccount = true});

  Future<void> verifyCode({required String email, required String code});

  Future<void> signIn({required String email, required String password});

  /// Sets the signed-in person's password. Their other devices are signed out.
  Future<void> setPassword(String password);

  Future<void> signOut();
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._auth);

  final GoTrueClient _auth;

  /// Kept on the account when a password is set. People can change it themselves, so it only decides which screen
  /// comes next, never what anyone may do.
  static const _passwordSetKey = 'password_set';

  @override
  String? get currentUserId => _auth.currentUser?.id;

  @override
  String? get currentEmail => _auth.currentUser?.email;

  @override
  Stream<String?> userIdChanges() => _auth.onAuthStateChange.map((state) => state.session?.user.id);

  @override
  bool get needsPassword {
    final user = _auth.currentUser;
    return user != null && user.userMetadata?[_passwordSetKey] != true;
  }

  @override
  Future<void> sendCode(String email, {bool createAccount = true}) => _guard(() async {
    try {
      await _auth.signInWithOtp(email: email, shouldCreateUser: createAccount);
    } on AuthException catch (e) {
      // Saying there's no account would tell anyone who uses Double Dat.
      if (createAccount || e.code != ErrorCode.otpDisabled.code) rethrow;
    }
  });

  @override
  Future<void> verifyCode({required String email, required String code}) =>
      _guard(() => _auth.verifyOTP(email: email, token: code, type: OtpType.email), isVerify: true);

  @override
  Future<void> signIn({required String email, required String password}) =>
      _guard(() => _auth.signInWithPassword(email: email, password: password));

  @override
  Future<void> setPassword(String password) =>
      _guard(() => _auth.updateUser(UserAttributes(password: password, data: const {_passwordSetKey: true})));

  @override
  Future<void> signOut() => _guard(_auth.signOut);

  Future<void> _guard(Future<void> Function() call, {bool isVerify = false}) async {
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
  if (code == 'invalid_credentials' || code == ErrorCode.emailNotConfirmed.code) return const WrongPasswordFailure();
  if (code == ErrorCode.weakPassword.code) return const WeakPasswordFailure();
  if (code == ErrorCode.samePassword.code) return const SamePasswordFailure();
  if (code == ErrorCode.reauthenticationNeeded.code || code == ErrorCode.sessionNotFound.code) {
    return const SignInAgainFailure();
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
