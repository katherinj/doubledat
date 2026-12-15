// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'push_setup.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Keeps this device registered for pushes while someone with a profile is signed in. Asks for notification
/// permission once they have a live duo: that's when the first push ("Maya liked Jess & Priya") can arrive, and
/// iOS only lets an app ask once. Runs again whenever the profile or duos reload; repeat runs cost nothing.

@ProviderFor(pushSetup)
final pushSetupProvider = PushSetupProvider._();

/// Keeps this device registered for pushes while someone with a profile is signed in. Asks for notification
/// permission once they have a live duo: that's when the first push ("Maya liked Jess & Priya") can arrive, and
/// iOS only lets an app ask once. Runs again whenever the profile or duos reload; repeat runs cost nothing.

final class PushSetupProvider extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// Keeps this device registered for pushes while someone with a profile is signed in. Asks for notification
  /// permission once they have a live duo: that's when the first push ("Maya liked Jess & Priya") can arrive, and
  /// iOS only lets an app ask once. Runs again whenever the profile or duos reload; repeat runs cost nothing.
  PushSetupProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pushSetupProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pushSetupHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return pushSetup(ref);
  }
}

String _$pushSetupHash() => r'13c2a0071e260cb31416b375a9fd0d79999ad579';
