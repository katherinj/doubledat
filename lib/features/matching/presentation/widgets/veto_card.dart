import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../duos/presentation/widgets/avatar_pair.dart';

/// A like my friend made that waits for my OK (DD-UXD-001 section 9, Veto card): my duo's chip,
/// the time left, who they liked, and "Veto" / "I'm in".
class VetoCard extends StatelessWidget {
  const VetoCard({
    super.key,
    required this.myDuoName,
    required this.myDuoColor,
    required this.friendName,
    required this.theirName,
    required this.theirInitials,
    required this.theirColor,
    required this.hoursLeft,
    required this.busy,
    required this.onVeto,
    required this.onApprove,
  });

  final String myDuoName;
  final Color myDuoColor;
  final String friendName;
  final String theirName;
  final (String, String) theirInitials;
  final DdAppColor theirColor;
  final int hoursLeft;
  final bool busy;
  final VoidCallback onVeto;
  final VoidCallback onApprove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(DdSpace.s4),
      decoration: BoxDecoration(
        color: DdColors.surface,
        borderRadius: BorderRadius.circular(DdRadius.lg),
        boxShadow: DdElevation.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: DdSpace.s3 - 2, vertical: DdSpace.s1),
                  decoration: BoxDecoration(color: myDuoColor, borderRadius: BorderRadius.circular(DdRadius.pill)),
                  child: Text(myDuoName, style: DdText.overline, overflow: TextOverflow.ellipsis),
                ),
              ),
              const SizedBox(width: DdSpace.s3),
              const Spacer(),
              Text(l10n.inboxHoursLeft(hoursLeft), style: DdText.caption.copyWith(color: DdColors.inkMuted)),
            ],
          ),
          const SizedBox(height: DdSpace.s3),
          Row(
            children: [
              AvatarPair(first: theirInitials.$1, second: theirInitials.$2, duo: theirColor),
              const SizedBox(width: DdSpace.s3),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: l10n.inboxFriendLiked(friendName, theirName),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: ' ${l10n.inboxGoesThrough}'),
                    ],
                  ),
                  style: DdText.bodySmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: DdSpace.s4 - 2),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(DdSize.cardButtonHeight),
                    side: const BorderSide(color: DdColors.border, width: 2),
                  ),
                  onPressed: busy ? null : onVeto,
                  child: Text(l10n.inboxVeto),
                ),
              ),
              const SizedBox(width: DdSpace.s3 - 2),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(DdSize.cardButtonHeight),
                    backgroundColor: myDuoColor,
                    foregroundColor: DdColors.ink,
                  ),
                  onPressed: busy ? null : onApprove,
                  child: Text(l10n.inboxImIn),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
