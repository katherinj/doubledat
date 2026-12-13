// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'background_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Changes the app background (D04 and D15). The profile refreshes, which re-themes the app.

@ProviderFor(BackgroundController)
final backgroundControllerProvider = BackgroundControllerProvider._();

/// Changes the app background (D04 and D15). The profile refreshes, which re-themes the app.
final class BackgroundControllerProvider extends $AsyncNotifierProvider<BackgroundController, void> {
  /// Changes the app background (D04 and D15). The profile refreshes, which re-themes the app.
  BackgroundControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backgroundControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backgroundControllerHash();

  @$internal
  @override
  BackgroundController create() => BackgroundController();
}

String _$backgroundControllerHash() => r'f5e793402f184192e3b867d6fd95e934b3a0ef7a';

/// Changes the app background (D04 and D15). The profile refreshes, which re-themes the app.

abstract class _$BackgroundController extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element as $ClassProviderElement<AnyNotifier<AsyncValue<void>, void>, AsyncValue<void>, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
