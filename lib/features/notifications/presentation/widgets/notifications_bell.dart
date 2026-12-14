import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../notifications_providers.dart';

/// The bell in the Inbox header, with a dot while there is something new.
class NotificationsBell extends ConsumerWidget {
  const NotificationsBell({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unread = ref.watch(hasUnreadNotificationsProvider);
    return Semantics(
      // Its own node, so it isn't read as part of the Inbox heading next to it.
      container: true,
      button: true,
      label: unread ? l10n.notificationsOpenUnread : l10n.notificationsOpen,
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        onTap: onTap,
        radius: DdSize.minTouch / 2,
        child: SizedBox.square(
          dimension: DdSize.minTouch,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(Icons.notifications_none, color: DdColors.ink),
              if (unread)
                Positioned(
                  top: DdSpace.s2 + 2,
                  right: DdSpace.s2 + 2,
                  child: Container(
                    key: const ValueKey('bellDot'),
                    width: DdSpace.s2 + 2,
                    height: DdSpace.s2 + 2,
                    decoration: BoxDecoration(
                      color: DdColors.pinkText,
                      shape: BoxShape.circle,
                      border: Border.all(color: DdColors.surface, width: 2),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
