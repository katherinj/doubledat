// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'opening_beat.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the splash heart has finished its first beat since the app opened. The router waits for it, so a fast
/// start doesn't cut the beat short. Later visits to the splash don't wait.

@ProviderFor(OpeningBeat)
final openingBeatProvider = OpeningBeatProvider._();

/// Whether the splash heart has finished its first beat since the app opened. The router waits for it, so a fast
/// start doesn't cut the beat short. Later visits to the splash don't wait.
final class OpeningBeatProvider extends $NotifierProvider<OpeningBeat, bool> {
  /// Whether the splash heart has finished its first beat since the app opened. The router waits for it, so a fast
  /// start doesn't cut the beat short. Later visits to the splash don't wait.
  OpeningBeatProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openingBeatProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openingBeatHash();

  @$internal
  @override
  OpeningBeat create() => OpeningBeat();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<bool>(value));
  }
}

String _$openingBeatHash() => r'2ff31396b8085b6673f3a679047d29478b305160';

/// Whether the splash heart has finished its first beat since the app opened. The router waits for it, so a fast
/// start doesn't cut the beat short. Later visits to the splash don't wait.

abstract class _$OpeningBeat extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<bool, bool>, bool, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
