// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_account_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// D14 delete account: explain, email a fresh code to prove it's you, then delete.

@ProviderFor(DeleteAccountController)
final deleteAccountControllerProvider = DeleteAccountControllerProvider._();

/// D14 delete account: explain, email a fresh code to prove it's you, then delete.
final class DeleteAccountControllerProvider extends $NotifierProvider<DeleteAccountController, DeleteAccountState> {
  /// D14 delete account: explain, email a fresh code to prove it's you, then delete.
  DeleteAccountControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deleteAccountControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deleteAccountControllerHash();

  @$internal
  @override
  DeleteAccountController create() => DeleteAccountController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeleteAccountState value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<DeleteAccountState>(value));
  }
}

String _$deleteAccountControllerHash() => r'034f754355ed53745c21f1ceb89062078c04a228';

/// D14 delete account: explain, email a fresh code to prove it's you, then delete.

abstract class _$DeleteAccountController extends $Notifier<DeleteAccountState> {
  DeleteAccountState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DeleteAccountState, DeleteAccountState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DeleteAccountState, DeleteAccountState>,
              DeleteAccountState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
