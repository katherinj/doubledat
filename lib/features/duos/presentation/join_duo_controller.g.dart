// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'join_duo_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(JoinDuoController)
final joinDuoControllerProvider = JoinDuoControllerProvider._();

final class JoinDuoControllerProvider extends $AsyncNotifierProvider<JoinDuoController, String?> {
  JoinDuoControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'joinDuoControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$joinDuoControllerHash();

  @$internal
  @override
  JoinDuoController create() => JoinDuoController();
}

String _$joinDuoControllerHash() => r'52afc9e7fde41d814439ff7ade9faa967bdb171c';

abstract class _$JoinDuoController extends $AsyncNotifier<String?> {
  FutureOr<String?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<String?>, String?>;
    final element =
        ref.element
            as $ClassProviderElement<AnyNotifier<AsyncValue<String?>, String?>, AsyncValue<String?>, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
