// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_setup_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Setting up a profile, one step at a time. Answers stay on the phone until the last step saves them together.

@ProviderFor(ProfileSetupController)
final profileSetupControllerProvider = ProfileSetupControllerProvider._();

/// Setting up a profile, one step at a time. Answers stay on the phone until the last step saves them together.
final class ProfileSetupControllerProvider extends $NotifierProvider<ProfileSetupController, ProfileSetupState> {
  /// Setting up a profile, one step at a time. Answers stay on the phone until the last step saves them together.
  ProfileSetupControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profileSetupControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profileSetupControllerHash();

  @$internal
  @override
  ProfileSetupController create() => ProfileSetupController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProfileSetupState value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<ProfileSetupState>(value));
  }
}

String _$profileSetupControllerHash() => r'b50ae8d482c010787fa3116c317c914a354312d4';

/// Setting up a profile, one step at a time. Answers stay on the phone until the last step saves them together.

abstract class _$ProfileSetupController extends $Notifier<ProfileSetupState> {
  ProfileSetupState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ProfileSetupState, ProfileSetupState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ProfileSetupState, ProfileSetupState>,
              ProfileSetupState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
