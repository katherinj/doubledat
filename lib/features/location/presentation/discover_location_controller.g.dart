// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'discover_location_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DiscoverLocation)
final discoverLocationProvider = DiscoverLocationProvider._();

final class DiscoverLocationProvider extends $AsyncNotifierProvider<DiscoverLocation, DiscoverLocationState> {
  DiscoverLocationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'discoverLocationProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$discoverLocationHash();

  @$internal
  @override
  DiscoverLocation create() => DiscoverLocation();
}

String _$discoverLocationHash() => r'f4c462d1ecdc17fc5289fb291597453345efa6f2';

abstract class _$DiscoverLocation extends $AsyncNotifier<DiscoverLocationState> {
  FutureOr<DiscoverLocationState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<DiscoverLocationState>, DiscoverLocationState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<DiscoverLocationState>, DiscoverLocationState>,
              AsyncValue<DiscoverLocationState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
