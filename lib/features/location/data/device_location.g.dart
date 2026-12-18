// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_location.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(deviceLocation)
final deviceLocationProvider = DeviceLocationProvider._();

final class DeviceLocationProvider extends $FunctionalProvider<DeviceLocation, DeviceLocation, DeviceLocation>
    with $Provider<DeviceLocation> {
  DeviceLocationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceLocationProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceLocationHash();

  @$internal
  @override
  $ProviderElement<DeviceLocation> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  DeviceLocation create(Ref ref) {
    return deviceLocation(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceLocation value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<DeviceLocation>(value));
  }
}

String _$deviceLocationHash() => r'940a308221ad22ea9943fd3952ea487eb4f42216';
