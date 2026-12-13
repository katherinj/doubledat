// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'duos_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(duosRepository)
final duosRepositoryProvider = DuosRepositoryProvider._();

final class DuosRepositoryProvider extends $FunctionalProvider<DuosRepository, DuosRepository, DuosRepository>
    with $Provider<DuosRepository> {
  DuosRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'duosRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$duosRepositoryHash();

  @$internal
  @override
  $ProviderElement<DuosRepository> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  DuosRepository create(Ref ref) {
    return duosRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DuosRepository value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<DuosRepository>(value));
  }
}

String _$duosRepositoryHash() => r'141bdb91db3e1af3b0beee70a0900e744d571b8e';

/// My live duos; empty when signed out.

@ProviderFor(myDuos)
final myDuosProvider = MyDuosProvider._();

/// My live duos; empty when signed out.

final class MyDuosProvider extends $FunctionalProvider<AsyncValue<List<MyDuo>>, List<MyDuo>, FutureOr<List<MyDuo>>>
    with $FutureModifier<List<MyDuo>>, $FutureProvider<List<MyDuo>> {
  /// My live duos; empty when signed out.
  MyDuosProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myDuosProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myDuosHash();

  @$internal
  @override
  $FutureProviderElement<List<MyDuo>> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<MyDuo>> create(Ref ref) {
    return myDuos(ref);
  }
}

String _$myDuosHash() => r'3cb8f4cc3604ee987b1dbae7f37d6b94c4967564';

/// Colors I have unlocked; empty when signed out.

@ProviderFor(unlockedColors)
final unlockedColorsProvider = UnlockedColorsProvider._();

/// Colors I have unlocked; empty when signed out.

final class UnlockedColorsProvider
    extends $FunctionalProvider<AsyncValue<List<UnlockedColor>>, List<UnlockedColor>, FutureOr<List<UnlockedColor>>>
    with $FutureModifier<List<UnlockedColor>>, $FutureProvider<List<UnlockedColor>> {
  /// Colors I have unlocked; empty when signed out.
  UnlockedColorsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unlockedColorsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unlockedColorsHash();

  @$internal
  @override
  $FutureProviderElement<List<UnlockedColor>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<UnlockedColor>> create(Ref ref) {
    return unlockedColors(ref);
  }
}

String _$unlockedColorsHash() => r'badafef47ad2e8874dd38ae37def07e83e8aed45';
