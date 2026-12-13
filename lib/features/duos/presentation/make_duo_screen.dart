import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/dd_colors.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/theme/dd_typography.dart';
import '../../../l10n/app_localizations.dart';
import '../../profile/data/profile_repository.dart';
import '../data/duos_repository.dart';
import '../domain/duo.dart';
import 'make_duo_controller.dart';
import 'widgets/duo_setup_step.dart';
import 'widgets/invite_step.dart';

/// D03 Make a duo. [pendingDuoId] opens set-up for a duo a friend already joined.
class MakeDuoScreen extends ConsumerStatefulWidget {
  const MakeDuoScreen({super.key, this.pendingDuoId, this.now = DateTime.now});

  final String? pendingDuoId;

  /// Clock for the invite expiry; tests pass a fixed one.
  final DateTime Function() now;

  @override
  ConsumerState<MakeDuoScreen> createState() => _MakeDuoScreenState();
}

class _MakeDuoScreenState extends ConsumerState<MakeDuoScreen> {
  // Coming back from sending the code is the natural moment to look for the friend.
  late final _lifecycle = AppLifecycleListener(
    onResume: () => ref.read(makeDuoControllerProvider(widget.pendingDuoId).notifier).checkForFriend(),
  );

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = makeDuoControllerProvider(widget.pendingDuoId);
    final controller = ref.read(provider.notifier);
    final state = ref.watch(provider);
    final myDuos = ref.watch(myDuosProvider).value ?? const <MyDuo>[];
    final myName = ref.watch(myProfileProvider).value?.firstName ?? '';

    ref.listen(provider, (_, next) {
      if (next.value?.createdDuoId case final duoId?) {
        context.goNamed(RouteNames.duoUnlocked, pathParameters: {'duoId': duoId});
      }
    });

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(icon: const Icon(Icons.arrow_back), tooltip: l10n.back, onPressed: () => _close(context)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: DdSpace.s5, vertical: DdSpace.s4),
          children: [
            Semantics(header: true, child: Text(l10n.makeDuoTitle, style: DdText.h2)),
            const SizedBox(height: DdSpace.s5),
            ...switch (state) {
              AsyncData(:final value) => [
                if (value.joinedDuo case final joined?)
                  DuoSetupStep(
                    joinedDuo: joined,
                    myName: myName,
                    unavailableColors: {
                      for (final d in myDuos)
                        if (d.duo.id != joined.duo.id) ?d.duo.color,
                    },
                    busy: value.busy,
                    onCreate: controller.createDuo,
                  )
                else if (myDuos.length >= maxLiveDuos)
                  const _LimitReached()
                else
                  InviteStep(
                    invite: value.invite,
                    busy: value.busy,
                    notJoinedYet: value.notJoinedYet,
                    now: widget.now(),
                    onGetCode: controller.getCode,
                    onCheck: controller.checkForFriend,
                  ),
                if (value.failure case final failure?) _FailureText(failure: failure),
              ],
              AsyncError(:final error) => [
                _FailureText(
                  failure: switch (error) {
                    final Failure failure => failure,
                    _ => const UnknownFailure(),
                  },
                ),
              ],
              _ => [Center(child: CircularProgressIndicator(semanticsLabel: l10n.loading))],
            },
          ],
        ),
      ),
    );
  }

  void _close(BuildContext context) => context.canPop() ? context.pop() : context.goNamed(RouteNames.duos);
}

class _LimitReached extends StatelessWidget {
  const _LimitReached();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.makeDuoLimitTitle, style: DdText.title),
        const SizedBox(height: DdSpace.s2),
        Text(l10n.makeDuoLimitBody, style: DdText.bodyText.copyWith(color: DdColors.inkMuted)),
      ],
    );
  }
}

class _FailureText extends StatelessWidget {
  const _FailureText({required this.failure});

  final Failure failure;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: DdSpace.s4),
      child: Semantics(
        liveRegion: true,
        child: Text(
          failureMessage(AppLocalizations.of(context), failure),
          style: DdText.bodySmall.copyWith(color: DdColors.danger),
        ),
      ),
    );
  }
}
