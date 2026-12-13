import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/dd_colors.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/theme/dd_typography.dart';
import '../../../core/widgets/dd_primary_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../profile/data/profile_repository.dart';
import '../../safety/presentation/leave_duo.dart';
import '../data/duos_repository.dart';
import '../domain/duo.dart';
import 'widgets/duo_card.dart';

/// D05 Your duos: up to three duos in their colors, plus a slot to make another.
class YourDuosScreen extends ConsumerStatefulWidget {
  const YourDuosScreen({super.key});

  @override
  ConsumerState<YourDuosScreen> createState() => _YourDuosScreenState();
}

class _YourDuosScreenState extends ConsumerState<YourDuosScreen> {
  // A friend may join or finish setting up while the app is in the background.
  late final _lifecycle = AppLifecycleListener(onResume: () => ref.invalidate(myDuosProvider));

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final duos = ref.watch(myDuosProvider);
    final count = duos.value?.length;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(myDuosProvider.future),
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: DdSpace.s5, vertical: DdSpace.s4),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(header: true, child: Text(l10n.duosTitle, style: DdText.h2)),
                  ),
                  if (count != null && count > 0) Text(l10n.duosCount(count), style: DdText.label),
                ],
              ),
              const SizedBox(height: DdSpace.s5),
              ...switch (duos) {
                AsyncData(:final value) when value.isEmpty => [const _EmptyState()],
                AsyncData(:final value) => [_DuoList(duos: value)],
                AsyncError(:final error, isLoading: false) => [_ErrorState(error: error)],
                _ => [
                  Padding(
                    padding: const EdgeInsets.only(top: DdSpace.s8),
                    child: Center(child: CircularProgressIndicator(semanticsLabel: l10n.loading)),
                  ),
                ],
              },
            ],
          ),
        ),
      ),
    );
  }
}

class _DuoList extends ConsumerWidget {
  const _DuoList({required this.duos});

  final List<MyDuo> duos;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(myProfileProvider).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final myDuo in duos) ...[
          DuoCard(
            myDuo: myDuo,
            myName: profile?.firstName ?? '',
            isBackground: myDuo.duo.color != null && myDuo.duo.color == profile?.backgroundColor,
            onSetUp: () => context.pushNamed(RouteNames.makeDuo, queryParameters: {Routes.duoIdParam: myDuo.duo.id}),
            onMore: () => openDuoMenu(context, ref, myDuo),
          ),
          const SizedBox(height: DdSpace.s4),
        ],
        if (duos.length < maxLiveDuos) const _MoreSlot(),
        const SizedBox(height: DdSpace.s2),
        TextButton(onPressed: () => context.pushNamed(RouteNames.join), child: Text(l10n.duosHaveCode)),
      ],
    );
  }
}

/// D05 locked slot: invite another friend.
class _MoreSlot extends StatelessWidget {
  const _MoreSlot();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => context.pushNamed(RouteNames.makeDuo),
        borderRadius: BorderRadius.circular(DdRadius.lg),
        child: Container(
          padding: const EdgeInsets.all(DdSpace.s5),
          decoration: BoxDecoration(
            color: DdColors.surface.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(DdRadius.lg),
            border: Border.all(color: DdColors.borderDashed, width: 2),
          ),
          child: Row(
            children: [
              Container(
                width: DdSize.minTouch,
                height: DdSize.minTouch,
                decoration: const BoxDecoration(color: DdColors.surface, shape: BoxShape.circle),
                child: const Icon(Icons.add, color: DdColors.ink),
              ),
              const SizedBox(width: DdSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.duosMoreSlotTitle, style: DdText.title),
                    Text(l10n.duosMoreSlotBody, style: DdText.caption),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(DdSpace.s6),
      decoration: BoxDecoration(
        color: DdColors.surface,
        borderRadius: BorderRadius.circular(DdRadius.lg),
        boxShadow: DdElevation.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.duosEmptyTitle, style: DdText.h3),
          const SizedBox(height: DdSpace.s2),
          Text(l10n.duosEmptyBody, style: DdText.bodyText.copyWith(color: DdColors.inkMuted)),
          const SizedBox(height: DdSpace.s5),
          DdPrimaryButton(label: l10n.duosMakeDuo, onPressed: () => context.pushNamed(RouteNames.makeDuo)),
          const SizedBox(height: DdSpace.s2),
          TextButton(onPressed: () => context.pushNamed(RouteNames.join), child: Text(l10n.duosHaveCode)),
        ],
      ),
    );
  }
}

class _ErrorState extends ConsumerWidget {
  const _ErrorState({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        const SizedBox(height: DdSpace.s6),
        Text(
          failureMessage(l10n, switch (error) {
            final Failure failure => failure,
            _ => const UnknownFailure(),
          }),
          style: DdText.bodyText,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: DdSpace.s4),
        OutlinedButton(onPressed: () => ref.invalidate(myDuosProvider), child: Text(l10n.tryAgain)),
      ],
    );
  }
}
