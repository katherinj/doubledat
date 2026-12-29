// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'set_password_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SetPasswordController)
final setPasswordControllerProvider = SetPasswordControllerProvider._();

final class SetPasswordControllerProvider extends $NotifierProvider<SetPasswordController, SetPasswordState> {
  SetPasswordControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'setPasswordControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$setPasswordControllerHash();

  @$internal
  @override
  SetPasswordController create() => SetPasswordController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SetPasswordState value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<SetPasswordState>(value));
  }
}

String _$setPasswordControllerHash() => r'146f800ae8e5c7fa41ea539ea8457806afe55830';

abstract class _$SetPasswordController extends $Notifier<SetPasswordState> {
  SetPasswordState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SetPasswordState, SetPasswordState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SetPasswordState, SetPasswordState>,
              SetPasswordState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
