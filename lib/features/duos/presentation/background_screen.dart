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
import 'background_controller.dart';
import 'widgets/background_option.dart';

/// D15 App background: white or any unlocked color; the rest are listed as still to discover.
class BackgroundScreen extends ConsumerWidget {
  const BackgroundScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unlocked = ref.watch(unlockedColorsProvider);
    final duos = ref.watch(myDuosProvider).value ?? const <MyDuo>[];
    final current = ref.watch(myProfileProvider).value?.backgroundColor ?? DdAppColors.white.key;
    final saving = ref.watch(backgroundControllerProvider);

    ref.listen(backgroundControllerProvider, (_, next) {
      if (next case AsyncError(:final error)) {
        final failure = switch (error) {
          final Failure failure => failure,
          _ => const UnknownFailure(),
        };
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, failure))));
      }
    });

    void pick(String key) {
      if (key == current || saving.isLoading) return;
      ref.read(backgroundControllerProvider.notifier).setBackground(key);
    }

    String sourceOf(UnlockedColor color) {
      final duo = duos.where((d) => d.duo.id == color.sourceDuo).firstOrNull;
      if (duo != null) return l10n.backgroundFromDuo(duo.partner?.firstName ?? l10n.duosYourFriend);
      return DdAppColors.byKey(color.color).kind == DdColorKind.mix ? l10n.backgroundFromMatch : '';
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.back,
          onPressed: () => context.canPop() ? context.pop() : context.goNamed(RouteNames.me),
        ),
      ),
      body: SafeArea(
        child: switch (unlocked) {
          AsyncData(:final value) => ListView(
            padding: const EdgeInsets.symmetric(horizontal: DdSpace.s5, vertical: DdSpace.s4),
            children: [
              Semantics(header: true, child: Text(l10n.backgroundTitle, style: DdText.h2)),
              const SizedBox(height: DdSpace.s2),
              Text(l10n.backgroundBody, style: DdText.bodyText.copyWith(color: DdColors.inkMuted)),
              const SizedBox(height: DdSpace.s5),
              BackgroundOption(
                color: DdAppColors.white,
                source: l10n.backgroundFromStart,
                selected: current == DdAppColors.white.key,
                onTap: () => pick(DdAppColors.white.key),
              ),
              for (final color in value)
                BackgroundOption(
                  color: DdAppColors.byKey(color.color),
                  source: sourceOf(color),
                  selected: current == color.color,
                  onTap: () => pick(color.color),
                ),
              const SizedBox(height: DdSpace.s5),
              Text(l10n.backgroundStillToDiscover, style: DdText.overline),
              const SizedBox(height: DdSpace.s3),
              for (final color in [...DdAppColors.duoColors, ...DdAppColors.mixes])
                if (!value.any((u) => u.color == color.key))
                  BackgroundOption(
                    color: color,
                    source: switch (color.parents) {
                      (final a, final b) => l10n.backgroundLockedMix(
                        DdAppColors.byKey(a).name.toLowerCase(),
                        DdAppColors.byKey(b).name.toLowerCase(),
                      ),
                      null => l10n.backgroundLockedDuo,
                    },
                    selected: false,
                    locked: true,
                  ),
            ],
          ),
          AsyncError(:final error, isLoading: false) => Center(
            child: Padding(
              padding: const EdgeInsets.all(DdSpace.s6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    failureMessage(l10n, switch (error) {
                      final Failure failure => failure,
                      _ => const UnknownFailure(),
                    }),
                    style: DdText.bodyText,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: DdSpace.s4),
                  OutlinedButton(onPressed: () => ref.invalidate(unlockedColorsProvider), child: Text(l10n.tryAgain)),
                ],
              ),
            ),
          ),
          _ => Center(child: CircularProgressIndicator(semanticsLabel: l10n.loading)),
        },
      ),
    );
  }
}
