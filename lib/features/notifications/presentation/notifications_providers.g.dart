// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notifications_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// My notifications for D13, newest first.

@ProviderFor(myNotifications)
final myNotificationsProvider = MyNotificationsProvider._();

/// My notifications for D13, newest first.

final class MyNotificationsProvider
    extends
        $FunctionalProvider<AsyncValue<List<AppNotification>>, List<AppNotification>, FutureOr<List<AppNotification>>>
    with $FutureModifier<List<AppNotification>>, $FutureProvider<List<AppNotification>> {
  /// My notifications for D13, newest first.
  MyNotificationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myNotificationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myNotificationsHash();

  @$internal
  @override
  $FutureProviderElement<List<AppNotification>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<AppNotification>> create(Ref ref) {
    return myNotifications(ref);
  }
}

String _$myNotificationsHash() => r'58747ef29d40181afe051bda43664cbd40222ee2';

/// Whether the bell shows its dot. A failed load shows no dot rather than an error.

@ProviderFor(hasUnreadNotifications)
final hasUnreadNotificationsProvider = HasUnreadNotificationsProvider._();

/// Whether the bell shows its dot. A failed load shows no dot rather than an error.

final class HasUnreadNotificationsProvider extends $FunctionalProvider<bool, bool, bool> with $Provider<bool> {
  /// Whether the bell shows its dot. A failed load shows no dot rather than an error.
  HasUnreadNotificationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hasUnreadNotificationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hasUnreadNotificationsHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return hasUnreadNotifications(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<bool>(value));
  }
}

String _$hasUnreadNotificationsHash() => r'5e8d4ec5dde064d6ea7c6cb04e6bc56dd6cfa5bd';
