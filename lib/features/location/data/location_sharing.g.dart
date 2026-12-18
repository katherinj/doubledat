// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'location_sharing.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(locationSharing)
final locationSharingProvider = LocationSharingProvider._();

final class LocationSharingProvider extends $FunctionalProvider<LocationSharing, LocationSharing, LocationSharing>
    with $Provider<LocationSharing> {
  LocationSharingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'locationSharingProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$locationSharingHash();

  @$internal
  @override
  $ProviderElement<LocationSharing> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  LocationSharing create(Ref ref) {
    return locationSharing(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocationSharing value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<LocationSharing>(value));
  }
}

String _$locationSharingHash() => r'409e547fcef2f7885f97bab5d0137a41a72b2a0d';
