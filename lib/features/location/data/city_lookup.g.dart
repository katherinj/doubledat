// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'city_lookup.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(cityLookup)
final cityLookupProvider = CityLookupProvider._();

final class CityLookupProvider extends $FunctionalProvider<CityLookup, CityLookup, CityLookup>
    with $Provider<CityLookup> {
  CityLookupProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cityLookupProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cityLookupHash();

  @$internal
  @override
  $ProviderElement<CityLookup> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  CityLookup create(Ref ref) {
    return cityLookup(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CityLookup value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<CityLookup>(value));
  }
}

String _$cityLookupHash() => r'a0375db86398c1bea473601789a6dc0a5b8ac1ef';
