// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'matching_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(matchingRepository)
final matchingRepositoryProvider = MatchingRepositoryProvider._();

final class MatchingRepositoryProvider
    extends $FunctionalProvider<MatchingRepository, MatchingRepository, MatchingRepository>
    with $Provider<MatchingRepository> {
  MatchingRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'matchingRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$matchingRepositoryHash();

  @$internal
  @override
  $ProviderElement<MatchingRepository> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  MatchingRepository create(Ref ref) {
    return matchingRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MatchingRepository value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<MatchingRepository>(value));
  }
}

String _$matchingRepositoryHash() => r'6d8a67473665c00d7e588ba0c1baa88c65f827dc';

/// My duos' waiting likes; empty when signed out.

@ProviderFor(myLikes)
final myLikesProvider = MyLikesProvider._();

/// My duos' waiting likes; empty when signed out.

final class MyLikesProvider
    extends $FunctionalProvider<AsyncValue<List<DuoLike>>, List<DuoLike>, FutureOr<List<DuoLike>>>
    with $FutureModifier<List<DuoLike>>, $FutureProvider<List<DuoLike>> {
  /// My duos' waiting likes; empty when signed out.
  MyLikesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myLikesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myLikesHash();

  @$internal
  @override
  $FutureProviderElement<List<DuoLike>> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<DuoLike>> create(Ref ref) {
    return myLikes(ref);
  }
}

String _$myLikesHash() => r'9978155c0a58f56e3d49752c1272715d3963d38d';

/// My duos' active matches; empty when signed out.

@ProviderFor(myMatches)
final myMatchesProvider = MyMatchesProvider._();

/// My duos' active matches; empty when signed out.

final class MyMatchesProvider
    extends $FunctionalProvider<AsyncValue<List<DuoMatch>>, List<DuoMatch>, FutureOr<List<DuoMatch>>>
    with $FutureModifier<List<DuoMatch>>, $FutureProvider<List<DuoMatch>> {
  /// My duos' active matches; empty when signed out.
  MyMatchesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myMatchesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myMatchesHash();

  @$internal
  @override
  $FutureProviderElement<List<DuoMatch>> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<DuoMatch>> create(Ref ref) {
    return myMatches(ref);
  }
}

String _$myMatchesHash() => r'9f0756222f84e380c02135fb743207afa7431bbb';
