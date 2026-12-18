// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'discovery_settings_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(discoverySettingsRepository)
final discoverySettingsRepositoryProvider = DiscoverySettingsRepositoryProvider._();

final class DiscoverySettingsRepositoryProvider
    extends $FunctionalProvider<DiscoverySettingsRepository, DiscoverySettingsRepository, DiscoverySettingsRepository>
    with $Provider<DiscoverySettingsRepository> {
  DiscoverySettingsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'discoverySettingsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$discoverySettingsRepositoryHash();

  @$internal
  @override
  $ProviderElement<DiscoverySettingsRepository> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  DiscoverySettingsRepository create(Ref ref) {
    return discoverySettingsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DiscoverySettingsRepository value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<DiscoverySettingsRepository>(value));
  }
}

String _$discoverySettingsRepositoryHash() => r'1f313fa43bf8fe8c4fc6cb5b22d4c79934b60978';

/// My Discover settings; the defaults when signed out.

@ProviderFor(discoverySettings)
final discoverySettingsProvider = DiscoverySettingsProvider._();

/// My Discover settings; the defaults when signed out.

final class DiscoverySettingsProvider
    extends $FunctionalProvider<AsyncValue<DiscoverySettings>, DiscoverySettings, FutureOr<DiscoverySettings>>
    with $FutureModifier<DiscoverySettings>, $FutureProvider<DiscoverySettings> {
  /// My Discover settings; the defaults when signed out.
  DiscoverySettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'discoverySettingsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$discoverySettingsHash();

  @$internal
  @override
  $FutureProviderElement<DiscoverySettings> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<DiscoverySettings> create(Ref ref) {
    return discoverySettings(ref);
  }
}

String _$discoverySettingsHash() => r'bf23be66a18766ec75b598089a8f1e0e5ea19916';
