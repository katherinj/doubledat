import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../duos/presentation/widgets/avatar_pair.dart';

/// Section heading in the Inbox ("NEEDS YOUR OK", "WAITING ON YOUR FRIEND"...).
class InboxHeading extends StatelessWidget {
  const InboxHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: DdSpace.s4, bottom: DdSpace.s3),
    child: Semantics(
      header: true,
      child: Text(text, style: DdText.overline.copyWith(color: DdColors.inkMuted)),
    ),
  );
}

/// A waiting like: a dot in the liked duo's color and one sentence.
class WaitingRow extends StatelessWidget {
  const WaitingRow({super.key, required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: DdSpace.s2),
      padding: const EdgeInsets.symmetric(horizontal: DdSpace.s4, vertical: DdSpace.s4 - 2),
      decoration: BoxDecoration(color: DdColors.surface, borderRadius: BorderRadius.circular(DdRadius.lg - 4)),
      child: Row(
        children: [
          ExcludeSemantics(
            child: SizedBox.square(
              dimension: DdSpace.s3,
              child: DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ),
          ),
          const SizedBox(width: DdSpace.s3),
          Expanded(child: Text(text, style: DdText.bodySmall)),
        ],
      ),
    );
  }
}

/// A match's group chat: both duos' initials, their name, the newest message, which of my duos matched,
/// and an unread dot. Opens the chat.
class MatchRow extends StatelessWidget {
  const MatchRow({
    super.key,
    required this.myInitials,
    required this.theirInitials,
    required this.myColor,
    required this.theirColor,
    required this.title,
    required this.preview,
    required this.subtitle,
    required this.onTap,
    this.unreadLabel,
  });

  final (String, String) myInitials;
  final (String, String) theirInitials;
  final DdAppColor myColor;
  final DdAppColor theirColor;
  final String title;
  final String preview;
  final String subtitle;
  final VoidCallback onTap;

  /// "2 unread messages" for screen readers when there is something unread; null otherwise.
  final String? unreadLabel;

  @override
  Widget build(BuildContext context) {
    final unread = unreadLabel != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: DdSpace.s2),
      child: Material(
        color: DdColors.surface,
        borderRadius: BorderRadius.circular(DdRadius.lg - 4),
        child: InkWell(
          borderRadius: BorderRadius.circular(DdRadius.lg - 4),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: DdSpace.s4 - 2, vertical: DdSpace.s3),
            child: Row(
              children: [
                AvatarPair(first: myInitials.$1, second: myInitials.$2, size: 36, duo: myColor),
                AvatarPair(first: theirInitials.$1, second: theirInitials.$2, size: 36, duo: theirColor),
                const SizedBox(width: DdSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: DdText.title),
                      Text(
                        preview,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DdText.bodySmall.copyWith(
                          color: unread ? DdColors.ink : DdColors.inkMuted,
                          fontWeight: unread ? FontWeight.w700 : null,
                        ),
                      ),
                      Text(subtitle, style: DdText.caption.copyWith(color: DdColors.inkMuted)),
                    ],
                  ),
                ),
                if (unreadLabel case final label?)
                  Semantics(
                    label: label,
                    child: const SizedBox.square(
                      dimension: DdSize.chatPillDot,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: DdColors.pinkText, shape: BoxShape.circle),
                      ),
                    ),
                  ),
                const Icon(Icons.chevron_right, color: DdColors.inkMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
