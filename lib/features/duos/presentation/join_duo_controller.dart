import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/failure.dart';
import '../../../core/telemetry/analytics.dart';
import '../data/duos_repository.dart';
import 'pending_invite.dart';

part 'join_duo_controller.g.dart';

/// Invite codes: "XO" + 6 digits, or one of the 10-character codes made before those, until it expires.
final _codePattern = RegExp(r'^(XO[0-9]{6}|[A-HJ-NP-Z2-9]{10})$');

/// Upper-cases and strips spaces and dashes, so "xo 482-913" works.
String normalizeInviteCode(String raw) => raw.toUpperCase().replaceAll(RegExp(r'[\s-]'), '');

bool isValidInviteCode(String code) => _codePattern.hasMatch(code);

@riverpod
class JoinDuoController extends _$JoinDuoController {
  @override
  FutureOr<String?> build() => null;

  /// Accepts the invite. On success the state holds the friend's first name (null if unknown).
  Future<void> join(String rawCode) async {
    final code = normalizeInviteCode(rawCode);
    if (!isValidInviteCode(code)) {
      state = AsyncError(const DuoFailure(DuoProblem.inviteInvalid), StackTrace.current);
      return;
    }
    state = const AsyncLoading();
    try {
      final duoId = await ref.read(duosRepositoryProvider).acceptInvite(code);
      ref.read(analyticsProvider).track(AnalyticsEvent.inviteAccepted);
      ref
        ..invalidate(myDuosProvider)
        ..read(pendingInviteCodeProvider.notifier).clear();
      final duos = await ref.read(myDuosProvider.future);
      if (!ref.mounted) return;
      final partner = duos.where((d) => d.duo.id == duoId).firstOrNull?.partner;
      state = AsyncData(partner?.firstName ?? '');
    } on Failure catch (failure, stack) {
      if (!ref.mounted) return;
      state = AsyncError(failure, stack);
    }
  }
}
