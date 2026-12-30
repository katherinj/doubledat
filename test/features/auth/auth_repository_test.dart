import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/features/auth/data/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('mapAuthException', () {
    test('rate limits become too-many-requests', () {
      expect(
        mapAuthException(const AuthException('slow down', code: 'over_email_send_rate_limit'), isVerify: false),
        isA<TooManyRequestsFailure>(),
      );
      expect(
        mapAuthException(const AuthException('slow down', statusCode: '429'), isVerify: true),
        isA<TooManyRequestsFailure>(),
      );
    });

    test('an expired or wrong code becomes invalid-code when verifying', () {
      expect(
        mapAuthException(const AuthException('expired', code: 'otp_expired', statusCode: '403'), isVerify: true),
        isA<InvalidCodeFailure>(),
      );
    });

    test('a deleted or suspended account is not called a wrong code', () {
      expect(
        mapAuthException(const AuthException('User is banned', code: 'user_banned', statusCode: '403'), isVerify: true),
        isA<EmailUnavailableFailure>(),
      );
    });

    test('only a refused code is called a wrong code when verifying', () {
      Failure map(String status) => mapAuthException(AuthException('x', statusCode: status), isVerify: true);
      expect(map('400'), isA<UnknownFailure>());
      expect(map('403'), isA<UnknownFailure>());
    });

    test('password problems become their own failures', () {
      Failure map(String code) => mapAuthException(AuthException('x', code: code, statusCode: '400'), isVerify: false);
      expect(map('invalid_credentials'), isA<WrongPasswordFailure>());
      expect(map('email_not_confirmed'), isA<WrongPasswordFailure>());
      expect(map('weak_password'), isA<WeakPasswordFailure>());
      expect(map('same_password'), isA<SamePasswordFailure>());
      expect(map('reauthentication_needed'), isA<SignInAgainFailure>());
    });

    test('other errors become unknown and never expose the raw message', () {
      expect(
        mapAuthException(const AuthException('db exploded', statusCode: '500'), isVerify: false),
        isA<UnknownFailure>(),
      );
      expect(mapAuthException(const AuthException('bad', statusCode: '403'), isVerify: false), isA<UnknownFailure>());
    });
  });
}
