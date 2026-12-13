// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'make_duo_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(MakeDuoController)
final makeDuoControllerProvider = MakeDuoControllerFamily._();

final class MakeDuoControllerProvider extends $AsyncNotifierProvider<MakeDuoController, MakeDuoState> {
  MakeDuoControllerProvider._({required MakeDuoControllerFamily super.from, required String? super.argument})
    : super(
        retry: null,
        name: r'makeDuoControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$makeDuoControllerHash();

  @override
  String toString() {
    return r'makeDuoControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  MakeDuoController create() => MakeDuoController();

  @override
  bool operator ==(Object other) {
    return other is MakeDuoControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$makeDuoControllerHash() => r'92680fd410919362f81f32185297e782784d19a1';

final class MakeDuoControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          MakeDuoController,
          AsyncValue<MakeDuoState>,
          MakeDuoState,
          FutureOr<MakeDuoState>,
          String?
        > {
  MakeDuoControllerFamily._()
    : super(
        retry: null,
        name: r'makeDuoControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MakeDuoControllerProvider call(String? pendingDuoId) =>
      MakeDuoControllerProvider._(argument: pendingDuoId, from: this);

  @override
  String toString() => r'makeDuoControllerProvider';
}

abstract class _$MakeDuoController extends $AsyncNotifier<MakeDuoState> {
  late final _$args = ref.$arg as String?;
  String? get pendingDuoId => _$args;

  FutureOr<MakeDuoState> build(String? pendingDuoId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<MakeDuoState>, MakeDuoState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<MakeDuoState>, MakeDuoState>,
              AsyncValue<MakeDuoState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
