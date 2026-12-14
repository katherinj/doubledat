// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'photos_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(photosRepository)
final photosRepositoryProvider = PhotosRepositoryProvider._();

final class PhotosRepositoryProvider extends $FunctionalProvider<PhotosRepository, PhotosRepository, PhotosRepository>
    with $Provider<PhotosRepository> {
  PhotosRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'photosRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$photosRepositoryHash();

  @$internal
  @override
  $ProviderElement<PhotosRepository> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  PhotosRepository create(Ref ref) {
    return photosRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PhotosRepository value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<PhotosRepository>(value));
  }
}

String _$photosRepositoryHash() => r'5a8711a3755cc7b86b81ac7d3655928a63d3fdb7';
