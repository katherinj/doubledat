import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../core/widgets/dd_round_icon_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../photos/presentation/widgets/hidden_duo_notice.dart';
import '../../domain/duo.dart';
import 'avatar_pair.dart';

/// A duo on Your duos (DD-UXD-001 section 9, Duo card (management)). Active duos fill with
/// their color; pending ones are white with a border and say who needs to act.
class DuoCard extends StatelessWidget {
  const DuoCard({
    super.key,
    required this.myDuo,
    required this.myName,
    required this.isBackground,
    required this.onSetUp,
    required this.onMore,
  });

  final MyDuo myDuo;
  final String myName;
  final bool isBackground;
  final VoidCallback onSetUp;

  /// Opens this duo's actions, such as leaving it.
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final duo = myDuo.duo;
    final partnerName = myDuo.partner?.firstName ?? l10n.duosYourFriend;
    final color = switch (duo.color) {
      final key? => DdAppColors.byKey(key),
      null => null,
    };
    final pending = myDuo.isPending;

    return Container(
      padding: const EdgeInsets.all(DdSpace.s5),
      decoration: BoxDecoration(
        color: pending || color == null ? DdColors.surface : color.color,
        borderRadius: BorderRadius.circular(DdRadius.lg),
        border: pending ? Border.all(color: DdColors.borderDashed, width: 2) : null,
        boxShadow: pending ? null : DdElevation.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: MergeSemantics(
                  child: Row(
                    children: [
                      AvatarPair(
                        first: initialOf(myName),
                        second: initialOf(myDuo.partner?.firstName),
                        firstId: myDuo.myId,
                        secondId: myDuo.partnerId,
                      ),
                      const SizedBox(width: DdSpace.s3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.duosPairName(partnerName), style: DdText.title),
                            if (duo.name case final name?)
                              Text(name, style: DdText.caption.copyWith(color: DdColors.ink)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: DdSpace.s2),
              DdRoundIconButton(label: l10n.moreOptions, icon: Icons.more_horiz, onTap: onMore),
            ],
          ),
          if (!pending && (isBackground || duo.groupHangOk)) ...[
            const SizedBox(height: DdSpace.s3),
            Wrap(
              spacing: DdSpace.s2,
              runSpacing: DdSpace.s2,
              children: [
                if (isBackground) _Badge(label: l10n.duosBackgroundBadge),
                if (duo.groupHangOk) _Badge(label: l10n.duosGroupHangTag),
              ],
            ),
          ],
          HiddenDuoNotice(myDuo: myDuo, compact: true),
          if (pending) ...[
            const SizedBox(height: DdSpace.s3),
            Text(
              myDuo.needsMySetUp ? l10n.duosPendingNeedsYou(partnerName) : l10n.duosPendingWaiting(partnerName),
              style: DdText.bodySmall,
            ),
            if (myDuo.needsMySetUp) ...[
              const SizedBox(height: DdSpace.s3),
              FilledButton(onPressed: onSetUp, child: Text(l10n.duosSetUp)),
            ],
          ],
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: DdSpace.s3, vertical: DdSpace.s1),
      decoration: BoxDecoration(
        color: DdColors.surface.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(DdRadius.pill),
      ),
      child: Text(label, style: DdText.caption.copyWith(color: DdColors.ink)),
    );
  }
}
