import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/failure.dart';
import '../../../core/telemetry/analytics.dart';
import '../data/duos_repository.dart';
import '../domain/duo.dart';

part 'make_duo_controller.freezed.dart';
part 'make_duo_controller.g.dart';

/// D03 flow: get a code -> wait for the friend -> name the duo and pick its color.
@freezed
abstract class MakeDuoState with _$MakeDuoState {
  const factory MakeDuoState({
    /// The code to share, once created.
    DuoInvite? invite,

    /// The pending duo the friend created by joining; set-up starts when this is set.
    MyDuo? joinedDuo,

    /// A request is running (getting a code, checking, creating).
    @Default(false) bool busy,

    /// The last check found that the friend hasn't joined yet.
    @Default(false) bool notJoinedYet,

    /// The last action failed.
    Failure? failure,

    /// Set once the duo is created, so the screen moves on to D04.
    String? createdDuoId,
  }) = _MakeDuoState;
}

@riverpod
class MakeDuoController extends _$MakeDuoController {
  /// [pendingDuoId] opens set-up directly for a duo a friend already joined.
  @override
  Future<MakeDuoState> build(String? pendingDuoId) async {
    if (pendingDuoId == null) return const MakeDuoState();
    final duos = await ref.read(myDuosProvider.future);
    final duo = duos.where((d) => d.duo.id == pendingDuoId && d.needsMySetUp).firstOrNull;
    if (duo == null) throw const DuoFailure(DuoProblem.notFound);
    return MakeDuoState(joinedDuo: duo);
  }

  MakeDuoState get _current => state.value ?? const MakeDuoState();

  Future<void> getCode() => _run((s) async {
    final invite = await ref.read(duosRepositoryProvider).createInvite();
    ref.read(analyticsProvider).track(AnalyticsEvent.inviteCreated);
    return s.copyWith(invite: invite, notJoinedYet: false);
  });

  /// Looks up whether the friend has used the code yet.
  Future<void> checkForFriend() async {
    if (_current.invite == null || _current.joinedDuo != null || _current.busy) return;
    await _run((s) async {
      final invite = s.invite;
      if (invite == null) return s;
      final duoId = await ref.read(duosRepositoryProvider).fetchInviteDuoId(invite.inviteId);
      if (duoId == null) return s.copyWith(notJoinedYet: true);
      ref.invalidate(myDuosProvider);
      final duos = await ref.read(myDuosProvider.future);
      final joined = duos.where((d) => d.duo.id == duoId).firstOrNull;
      return joined == null ? s.copyWith(notJoinedYet: true) : s.copyWith(joinedDuo: joined, notJoinedYet: false);
    });
  }

  Future<void> createDuo({required String name, required String color}) => _run((s) async {
    final joined = s.joinedDuo;
    if (joined == null) return s;
    final trimmed = name.trim();
    final duo = await ref
        .read(duosRepositoryProvider)
        .createDuo(duoId: joined.duo.id, name: trimmed.isEmpty ? null : trimmed, color: color);
    ref.read(analyticsProvider).track(AnalyticsEvent.duoCreated);
    ref
      ..invalidate(myDuosProvider)
      ..invalidate(unlockedColorsProvider);
    return s.copyWith(createdDuoId: duo.id);
  });

  Future<void> _run(Future<MakeDuoState> Function(MakeDuoState) action) async {
    final before = _current;
    state = AsyncData(before.copyWith(busy: true, failure: null));
    try {
      final after = await action(before);
      if (!ref.mounted) return;
      state = AsyncData(after.copyWith(busy: false, failure: null));
    } on Failure catch (failure) {
      if (!ref.mounted) return;
      state = AsyncData(before.copyWith(busy: false, failure: failure));
    }
  }
}
