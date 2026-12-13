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
import '../data/duos_repository.dart';
import '../domain/duo.dart';
import 'background_controller.dart';

/// D04 Color unlocked: offered right after a duo is created.
class ColorUnlockedScreen extends ConsumerWidget {
  const ColorUnlockedScreen({super.key, required this.duoId});

  final String duoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final duos = ref.watch(myDuosProvider);
    final myDuo = duos.value?.where((d) => d.duo.id == duoId).firstOrNull;
    final colorKey = myDuo?.duo.color;

    void done() => context.goNamed(RouteNames.duos);

    if (myDuo == null || colorKey == null) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: duos.isLoading
                ? CircularProgressIndicator(semanticsLabel: l10n.loading)
                : TextButton(onPressed: done, child: Text(l10n.duosTitle)),
          ),
        ),
      );
    }

    final color = DdAppColors.byKey(colorKey);
    final partnerName = myDuo.partner?.firstName ?? l10n.duosYourFriend;
    final unlockedDuoColors = (duos.value ?? const <MyDuo>[]).where((d) => d.duo.color != null).length;
    final saving = ref.watch(backgroundControllerProvider);
    final error = switch (saving) {
      AsyncError(:final error) => switch (error) {
        final Failure failure => failure,
        _ => const UnknownFailure(),
      },
      _ => null,
    };

    return Scaffold(
      backgroundColor: color.tint,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(DdSpace.s6),
          children: [
            const SizedBox(height: DdSpace.s6),
            Center(
              child: ExcludeSemantics(
                child: Container(
                  width: DdSize.unlockSwatch,
                  height: DdSize.unlockSwatch,
                  decoration: BoxDecoration(
                    color: color.color,
                    shape: BoxShape.circle,
                    border: Border.all(color: DdColors.surface, width: 6),
                    boxShadow: DdElevation.raised,
                  ),
                ),
              ),
            ),
            const SizedBox(height: DdSpace.s6),
            Text(l10n.unlockedOverline, style: DdText.overline, textAlign: TextAlign.center),
            const SizedBox(height: DdSpace.s2),
            Semantics(
              header: true,
              liveRegion: true,
              child: Text(l10n.unlockedTitle(color.name), style: DdText.h1, textAlign: TextAlign.center),
            ),
            const SizedBox(height: DdSpace.s3),
            Text(
              l10n.unlockedBody(partnerName, color.name.toLowerCase()),
              style: DdText.bodyText.copyWith(color: DdColors.inkMuted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: DdSpace.s3),
            Text(
              l10n.unlockedCount(unlockedDuoColors.clamp(1, maxLiveDuos)),
              style: DdText.label,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: DdSpace.s8),
            DdPrimaryButton(
              label: l10n.unlockedMakeBackground(color.name.toLowerCase()),
              loading: saving.isLoading,
              onPressed: () async {
                final ok = await ref.read(backgroundControllerProvider.notifier).setBackground(color.key);
                if (ok && context.mounted) done();
              },
            ),
            if (error != null) ...[
              const SizedBox(height: DdSpace.s2),
              Text(
                failureMessage(l10n, error),
                style: DdText.bodySmall.copyWith(color: DdColors.danger),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: DdSpace.s2),
            TextButton(onPressed: done, child: Text(l10n.unlockedKeep)),
            Text(l10n.unlockedChangeLater, style: DdText.caption, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
