// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'photo_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The path of [userId]'s main approved photo, or null.

@ProviderFor(mainPhotoPath)
final mainPhotoPathProvider = MainPhotoPathFamily._();

/// The path of [userId]'s main approved photo, or null.

final class MainPhotoPathProvider extends $FunctionalProvider<AsyncValue<String?>, String?, FutureOr<String?>>
    with $FutureModifier<String?>, $FutureProvider<String?> {
  /// The path of [userId]'s main approved photo, or null.
  MainPhotoPathProvider._({required MainPhotoPathFamily super.from, required String super.argument})
    : super(
        retry: null,
        name: r'mainPhotoPathProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mainPhotoPathHash();

  @override
  String toString() {
    return r'mainPhotoPathProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<String?> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<String?> create(Ref ref) {
    final argument = this.argument as String;
    return mainPhotoPath(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MainPhotoPathProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$mainPhotoPathHash() => r'641ac17cf3c70ba8565111812e3af2108cffb5ba';

/// The path of [userId]'s main approved photo, or null.

final class MainPhotoPathFamily extends $Family with $FunctionalFamilyOverride<FutureOr<String?>, String> {
  MainPhotoPathFamily._()
    : super(
        retry: null,
        name: r'mainPhotoPathProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The path of [userId]'s main approved photo, or null.

  MainPhotoPathProvider call(String userId) => MainPhotoPathProvider._(argument: userId, from: this);

  @override
  String toString() => r'mainPhotoPathProvider';
}

/// A link to the photo at [path]. Kept while it still has a few minutes left, then fetched again.

@ProviderFor(photoUrl)
final photoUrlProvider = PhotoUrlFamily._();

/// A link to the photo at [path]. Kept while it still has a few minutes left, then fetched again.

final class PhotoUrlProvider extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  /// A link to the photo at [path]. Kept while it still has a few minutes left, then fetched again.
  PhotoUrlProvider._({required PhotoUrlFamily super.from, required String super.argument})
    : super(
        retry: null,
        name: r'photoUrlProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$photoUrlHash();

  @override
  String toString() {
    return r'photoUrlProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    final argument = this.argument as String;
    return photoUrl(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PhotoUrlProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$photoUrlHash() => r'b87c479eda43abb7fab95d3d11d15c9534819db0';

/// A link to the photo at [path]. Kept while it still has a few minutes left, then fetched again.

final class PhotoUrlFamily extends $Family with $FunctionalFamilyOverride<FutureOr<String>, String> {
  PhotoUrlFamily._()
    : super(
        retry: null,
        name: r'photoUrlProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A link to the photo at [path]. Kept while it still has a few minutes left, then fetched again.

  PhotoUrlProvider call(String path) => PhotoUrlProvider._(argument: path, from: this);

  @override
  String toString() => r'photoUrlProvider';
}

/// Turns a link into an image. Tests swap in an in-memory image so nothing touches the network.

@ProviderFor(photoImage)
final photoImageProvider = PhotoImageProvider._();

/// Turns a link into an image. Tests swap in an in-memory image so nothing touches the network.

final class PhotoImageProvider
    extends
        $FunctionalProvider<
          ImageProvider<Object> Function(String url),
          ImageProvider<Object> Function(String url),
          ImageProvider<Object> Function(String url)
        >
    with $Provider<ImageProvider<Object> Function(String url)> {
  /// Turns a link into an image. Tests swap in an in-memory image so nothing touches the network.
  PhotoImageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'photoImageProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$photoImageHash();

  @$internal
  @override
  $ProviderElement<ImageProvider<Object> Function(String url)> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ImageProvider<Object> Function(String url) create(Ref ref) {
    return photoImage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ImageProvider<Object> Function(String url) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ImageProvider<Object> Function(String url)>(value),
    );
  }
}

String _$photoImageHash() => r'e90818884621521468914afb06d8a5ae4e682976';
