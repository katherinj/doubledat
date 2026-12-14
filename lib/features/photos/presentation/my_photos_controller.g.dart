// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_photos_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// My three photo slots (D02): add, remove and choose the main photo.

@ProviderFor(MyPhotosController)
final myPhotosControllerProvider = MyPhotosControllerProvider._();

/// My three photo slots (D02): add, remove and choose the main photo.
final class MyPhotosControllerProvider extends $AsyncNotifierProvider<MyPhotosController, MyPhotosState> {
  /// My three photo slots (D02): add, remove and choose the main photo.
  MyPhotosControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myPhotosControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myPhotosControllerHash();

  @$internal
  @override
  MyPhotosController create() => MyPhotosController();
}

String _$myPhotosControllerHash() => r'b1a2ef783c2678571c72c6d977bcbf7d39c657c5';

/// My three photo slots (D02): add, remove and choose the main photo.

abstract class _$MyPhotosController extends $AsyncNotifier<MyPhotosState> {
  FutureOr<MyPhotosState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<MyPhotosState>, MyPhotosState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<MyPhotosState>, MyPhotosState>,
              AsyncValue<MyPhotosState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
