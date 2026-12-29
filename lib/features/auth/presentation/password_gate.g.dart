// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'password_gate.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the signed-in person has to set a password before going on: they don't have one yet, or they're here
/// because they forgot it. The router keeps them on the password screen until then.

@ProviderFor(PasswordGate)
final passwordGateProvider = PasswordGateProvider._();

/// Whether the signed-in person has to set a password before going on: they don't have one yet, or they're here
/// because they forgot it. The router keeps them on the password screen until then.
final class PasswordGateProvider extends $NotifierProvider<PasswordGate, bool> {
  /// Whether the signed-in person has to set a password before going on: they don't have one yet, or they're here
  /// because they forgot it. The router keeps them on the password screen until then.
  PasswordGateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'passwordGateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$passwordGateHash();

  @$internal
  @override
  PasswordGate create() => PasswordGate();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<bool>(value));
  }
}

String _$passwordGateHash() => r'06c8a7f3be7a9727fa635d544079a7a909639011';

/// Whether the signed-in person has to set a password before going on: they don't have one yet, or they're here
/// because they forgot it. The router keeps them on the password screen until then.

abstract class _$PasswordGate extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<bool, bool>, bool, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
