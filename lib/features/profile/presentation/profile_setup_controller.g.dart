// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_setup_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ProfileSetupController)
final profileSetupControllerProvider = ProfileSetupControllerProvider._();

final class ProfileSetupControllerProvider extends $AsyncNotifierProvider<ProfileSetupController, void> {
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
}

String _$profileSetupControllerHash() => r'6e06c404e947f55ddd2595a24025fa4bfb3555fd';

abstract class _$ProfileSetupController extends $AsyncNotifier<void> {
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

/// Edit profile (from Me): saves through `update_profile`. Data(true) means saved.

@ProviderFor(EditProfileController)
final editProfileControllerProvider = EditProfileControllerProvider._();

/// Edit profile (from Me): saves through `update_profile`. Data(true) means saved.
final class EditProfileControllerProvider extends $AsyncNotifierProvider<EditProfileController, bool> {
  /// Edit profile (from Me): saves through `update_profile`. Data(true) means saved.
  EditProfileControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'editProfileControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$editProfileControllerHash();

  @$internal
  @override
  EditProfileController create() => EditProfileController();
}

String _$editProfileControllerHash() => r'731585136d83cacffa7581e6f027e5e818638fc2';

/// Edit profile (from Me): saves through `update_profile`. Data(true) means saved.

abstract class _$EditProfileController extends $AsyncNotifier<bool> {
  FutureOr<bool> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element as $ClassProviderElement<AnyNotifier<AsyncValue<bool>, bool>, AsyncValue<bool>, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
