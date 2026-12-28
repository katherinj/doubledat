// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'current_city.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(currentCity)
final currentCityProvider = CurrentCityProvider._();

final class CurrentCityProvider extends $FunctionalProvider<CurrentCity, CurrentCity, CurrentCity>
    with $Provider<CurrentCity> {
  CurrentCityProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentCityProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentCityHash();

  @$internal
  @override
  $ProviderElement<CurrentCity> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  CurrentCity create(Ref ref) {
    return currentCity(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CurrentCity value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<CurrentCity>(value));
  }
}

String _$currentCityHash() => r'1c1c066774bff46cba0682205bf53b4665b251bc';
