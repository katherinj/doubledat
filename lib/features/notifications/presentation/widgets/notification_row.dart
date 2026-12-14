import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/app_notification.dart';

/// One D13 row: an icon for what happened, the line, how long ago, and a dot while it's new.
class NotificationRow extends StatelessWidget {
  const NotificationRow({
    super.key,
    required this.text,
    required this.age,
    required this.kind,
    required this.unread,
    required this.onTap,
  });

  final String text;
  final String age;
  final NotificationKind kind;
  final bool unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (icon, fill) = switch (kind) {
      NotificationKind.likeToVeto => (Icons.favorite, DdColors.pinkSoft),
      NotificationKind.likeVetoed => (Icons.close, DdColors.lavenderBg),
      NotificationKind.match => (Icons.celebration_outlined, DdColors.blueSoft),
      NotificationKind.message => (Icons.chat_bubble_outline, DdColors.blueSoft),
    };
    return Semantics(
      container: true,
      button: true,
      label: [if (unread) l10n.notificationsUnread, text, age].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: DdColors.surface,
        borderRadius: BorderRadius.circular(DdRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(DdRadius.md),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: DdSize.minTouch),
            child: Padding(
              padding: const EdgeInsets.all(DdSpace.s3),
              child: Row(
                children: [
                  Container(
                    width: DdSize.chatAvatar,
                    height: DdSize.chatAvatar,
                    decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
                    child: Icon(icon, size: DdSize.iconSmall, color: DdColors.ink),
                  ),
                  const SizedBox(width: DdSpace.s3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(text, style: DdText.bodyText),
                        const SizedBox(height: DdSpace.s1),
                        Text(age, style: DdText.caption.copyWith(color: DdColors.inkMuted)),
                      ],
                    ),
                  ),
                  if (unread) ...[
                    const SizedBox(width: DdSpace.s2),
                    Container(
                      key: const ValueKey('unreadDot'),
                      width: DdSize.chatPillDot,
                      height: DdSize.chatPillDot,
                      decoration: const BoxDecoration(color: DdColors.pinkText, shape: BoxShape.circle),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
