// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_invite.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A friend's invite code entered before signing up. Kept in memory only: it is used as soon
/// as the profile exists, then cleared.

@ProviderFor(PendingInviteCode)
final pendingInviteCodeProvider = PendingInviteCodeProvider._();

/// A friend's invite code entered before signing up. Kept in memory only: it is used as soon
/// as the profile exists, then cleared.
final class PendingInviteCodeProvider extends $NotifierProvider<PendingInviteCode, String?> {
  /// A friend's invite code entered before signing up. Kept in memory only: it is used as soon
  /// as the profile exists, then cleared.
  PendingInviteCodeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingInviteCodeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingInviteCodeHash();

  @$internal
  @override
  PendingInviteCode create() => PendingInviteCode();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<String?>(value));
  }
}

String _$pendingInviteCodeHash() => r'0fda516fc8cc7843719389b2246a6cd0097a81a2';

/// A friend's invite code entered before signing up. Kept in memory only: it is used as soon
/// as the profile exists, then cleared.

abstract class _$PendingInviteCode extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<String?, String?>, String?, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
