// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'discover_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The duo I'm "swiping as" on Discover. Null means the first active duo.

@ProviderFor(DiscoverSelection)
final discoverSelectionProvider = DiscoverSelectionProvider._();

/// The duo I'm "swiping as" on Discover. Null means the first active duo.
final class DiscoverSelectionProvider extends $NotifierProvider<DiscoverSelection, String?> {
  /// The duo I'm "swiping as" on Discover. Null means the first active duo.
  DiscoverSelectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'discoverSelectionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$discoverSelectionHash();

  @$internal
  @override
  DiscoverSelection create() => DiscoverSelection();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<String?>(value));
  }
}

String _$discoverSelectionHash() => r'645b66bddf1fc8a4cbf66232ec0a87e786f85908';

/// The duo I'm "swiping as" on Discover. Null means the first active duo.

abstract class _$DiscoverSelection extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<String?, String?>, String?, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}

/// My active duos, the ones that can swipe.

@ProviderFor(swipingDuos)
final swipingDuosProvider = SwipingDuosProvider._();

/// My active duos, the ones that can swipe.

final class SwipingDuosProvider extends $FunctionalProvider<AsyncValue<List<MyDuo>>, List<MyDuo>, FutureOr<List<MyDuo>>>
    with $FutureModifier<List<MyDuo>>, $FutureProvider<List<MyDuo>> {
  /// My active duos, the ones that can swipe.
  SwipingDuosProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'swipingDuosProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$swipingDuosHash();

  @$internal
  @override
  $FutureProviderElement<List<MyDuo>> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<MyDuo>> create(Ref ref) {
    return swipingDuos(ref);
  }
}

String _$swipingDuosHash() => r'99b34c2c108aef0cddb23b8e3c66b8d1a7134eff';

/// The selected swiping duo, falling back to the first active one; null when I have none.

@ProviderFor(swipingAs)
final swipingAsProvider = SwipingAsProvider._();

/// The selected swiping duo, falling back to the first active one; null when I have none.

final class SwipingAsProvider extends $FunctionalProvider<AsyncValue<MyDuo?>, MyDuo?, FutureOr<MyDuo?>>
    with $FutureModifier<MyDuo?>, $FutureProvider<MyDuo?> {
  /// The selected swiping duo, falling back to the first active one; null when I have none.
  SwipingAsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'swipingAsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$swipingAsHash();

  @$internal
  @override
  $FutureProviderElement<MyDuo?> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<MyDuo?> create(Ref ref) {
    return swipingAs(ref);
  }
}

String _$swipingAsHash() => r'21b1957b3852217386d9dd1f67eaccb6be09e2c6';

/// The cards left to decide on for one of my duos. A card leaves the deck once a like or pass succeeds.

@ProviderFor(DiscoverDeck)
final discoverDeckProvider = DiscoverDeckFamily._();

/// The cards left to decide on for one of my duos. A card leaves the deck once a like or pass succeeds.
final class DiscoverDeckProvider extends $AsyncNotifierProvider<DiscoverDeck, List<DiscoverDuo>> {
  /// The cards left to decide on for one of my duos. A card leaves the deck once a like or pass succeeds.
  DiscoverDeckProvider._({required DiscoverDeckFamily super.from, required String super.argument})
    : super(
        retry: null,
        name: r'discoverDeckProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$discoverDeckHash();

  @override
  String toString() {
    return r'discoverDeckProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DiscoverDeck create() => DiscoverDeck();

  @override
  bool operator ==(Object other) {
    return other is DiscoverDeckProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$discoverDeckHash() => r'0de7d53b49622b2453375313bcfc69a0a90daec0';

/// The cards left to decide on for one of my duos. A card leaves the deck once a like or pass succeeds.

final class DiscoverDeckFamily extends $Family
    with
        $ClassFamilyOverride<
          DiscoverDeck,
          AsyncValue<List<DiscoverDuo>>,
          List<DiscoverDuo>,
          FutureOr<List<DiscoverDuo>>,
          String
        > {
  DiscoverDeckFamily._()
    : super(
        retry: null,
        name: r'discoverDeckProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The cards left to decide on for one of my duos. A card leaves the deck once a like or pass succeeds.

  DiscoverDeckProvider call(String myDuoId) => DiscoverDeckProvider._(argument: myDuoId, from: this);

  @override
  String toString() => r'discoverDeckProvider';
}

/// The cards left to decide on for one of my duos. A card leaves the deck once a like or pass succeeds.

abstract class _$DiscoverDeck extends $AsyncNotifier<List<DiscoverDuo>> {
  late final _$args = ref.$arg as String;
  String get myDuoId => _$args;

  FutureOr<List<DiscoverDuo>> build(String myDuoId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<DiscoverDuo>>, List<DiscoverDuo>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<DiscoverDuo>>, List<DiscoverDuo>>,
              AsyncValue<List<DiscoverDuo>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
