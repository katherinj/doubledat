// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attestation_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(attestationRepository)
final attestationRepositoryProvider = AttestationRepositoryProvider._();

final class AttestationRepositoryProvider
    extends $FunctionalProvider<AttestationRepository, AttestationRepository, AttestationRepository>
    with $Provider<AttestationRepository> {
  AttestationRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'attestationRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$attestationRepositoryHash();

  @$internal
  @override
  $ProviderElement<AttestationRepository> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  AttestationRepository create(Ref ref) {
    return attestationRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AttestationRepository value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<AttestationRepository>(value));
  }
}

String _$attestationRepositoryHash() => r'd7fb2702f06541adbd56ee08b8f5aef650a41bd8';
