import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/features/attestation/data/attestation_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('mapAttestationStatus', () {
    test('a refused device check maps to DeviceNotVerifiedFailure', () {
      expect(mapAttestationStatus(403, Exception()), isA<DeviceNotVerifiedFailure>());
    });

    test('too many checks map to TooManyRequestsFailure', () {
      expect(mapAttestationStatus(429, Exception()), isA<TooManyRequestsFailure>());
    });

    test('an expired sign-in maps to NotSignedInFailure', () {
      expect(mapAttestationStatus(401, Exception()), isA<NotSignedInFailure>());
    });

    test('anything else is unknown, so raw server text never reaches the screen', () {
      expect(mapAttestationStatus(500, Exception('stack trace')), isA<UnknownFailure>());
      expect(mapAttestationStatus(503, Exception()), isA<UnknownFailure>());
    });
  });

  test('when App Check makes no token, the device is not verified and nothing is sent', () async {
    final client = SupabaseClient('http://127.0.0.1:9', 'test-publishable-key');
    addTearDown(client.dispose);
    final repo = SupabaseAttestationRepository(client, () async => null);
    await expectLater(repo.attest(), throwsA(isA<DeviceNotVerifiedFailure>()));
  });

  test('without Firebase configured, the check is skipped', () async {
    await expectLater(const SkippedAttestationRepository().attest(), completes);
  });
}
