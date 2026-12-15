// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'setup_photos_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Photos chosen on D02 during profile setup. `add_photo` needs a saved profile, so they stay on the phone
/// until the profile is saved; then [ProfileSetupController] uploads them in order.

@ProviderFor(SetupPhotosController)
final setupPhotosControllerProvider = SetupPhotosControllerProvider._();

/// Photos chosen on D02 during profile setup. `add_photo` needs a saved profile, so they stay on the phone
/// until the profile is saved; then [ProfileSetupController] uploads them in order.
final class SetupPhotosControllerProvider extends $NotifierProvider<SetupPhotosController, SetupPhotosState> {
  /// Photos chosen on D02 during profile setup. `add_photo` needs a saved profile, so they stay on the phone
  /// until the profile is saved; then [ProfileSetupController] uploads them in order.
  SetupPhotosControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'setupPhotosControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$setupPhotosControllerHash();

  @$internal
  @override
  SetupPhotosController create() => SetupPhotosController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SetupPhotosState value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<SetupPhotosState>(value));
  }
}

String _$setupPhotosControllerHash() => r'b3569c825f63cc42bc85cb02da315d3deab8ba81';

/// Photos chosen on D02 during profile setup. `add_photo` needs a saved profile, so they stay on the phone
/// until the profile is saved; then [ProfileSetupController] uploads them in order.

abstract class _$SetupPhotosController extends $Notifier<SetupPhotosState> {
  SetupPhotosState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SetupPhotosState, SetupPhotosState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SetupPhotosState, SetupPhotosState>,
              SetupPhotosState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
