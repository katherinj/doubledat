import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/dd_colors.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/theme/dd_typography.dart';
import '../../../core/widgets/dd_message_state.dart';
import '../../../l10n/app_localizations.dart';
import '../data/notifications_repository.dart';
import '../domain/app_notification.dart';
import 'notification_text.dart';
import 'notifications_providers.dart';
import 'widgets/notification_row.dart';

/// D13 Notifications (adapted from S14): likes to veto, vetoes and matches, Today and Earlier, unread dots.
/// Opening it marks everything read on the server; the dots stay until the next visit so you can see what's new.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key, this.clock = DateTime.now});

  /// Injected so tests can fix "now" for Today, Earlier and "5m ago".
  final DateTime Function() clock;

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _markedRead = false;

  Future<void> _refresh() async {
    ref.invalidate(myNotificationsProvider);
    await ref.read(myNotificationsProvider.future);
  }

  /// Best effort: if it fails, the dots are simply still there next time.
  void _markAllRead(List<AppNotification> items) {
    if (_markedRead || !items.any((n) => n.unread)) return;
    _markedRead = true;
    ref.read(notificationsRepositoryProvider).markRead().ignore();
  }

  void _open(AppNotification n) {
    switch (n.kind) {
      case NotificationKind.likeToVeto || NotificationKind.likeVetoed:
        context.goNamed(RouteNames.inbox);
      case NotificationKind.match || NotificationKind.message:
        if (n.matchId case final matchId?) {
          context.pushNamed(RouteNames.chat, pathParameters: {'matchId': matchId});
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(myNotificationsProvider);
    if (state case AsyncData(:final value)) _markAllRead(value);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.back,
          onPressed: () => context.canPop() ? context.pop() : context.goNamed(RouteNames.inbox),
        ),
        title: Semantics(header: true, child: Text(l10n.notificationsTitle, style: DdText.h3)),
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: DdSpace.s5, vertical: DdSpace.s2),
            children: switch (state) {
              AsyncData(:final value) when value.isEmpty => [
                const SizedBox(height: DdSpace.s3),
                DdMessageState(title: l10n.notificationsEmptyTitle, body: l10n.notificationsEmptyBody),
              ],
              AsyncData(:final value) => _sections(l10n, value),
              AsyncError(:final error, isLoading: false) => [DdErrorState(error: error, onRetry: _refresh)],
              _ => [const DdLoadingState()],
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _sections(AppLocalizations l10n, List<AppNotification> items) {
    final now = widget.clock();
    final today = [
      for (final n in items)
        if (isSameDay(n.createdAt.toLocal(), now.toLocal())) n,
    ];
    final earlier = [
      for (final n in items)
        if (!isSameDay(n.createdAt.toLocal(), now.toLocal())) n,
    ];
    return [
      for (final (label, group) in [(l10n.notificationsToday, today), (l10n.notificationsEarlier, earlier)])
        if (group.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(top: DdSpace.s4, bottom: DdSpace.s2),
            child: Semantics(
              header: true,
              child: Text(label.toUpperCase(), style: DdText.label.copyWith(color: DdColors.inkMuted)),
            ),
          ),
          for (final n in group) ...[
            NotificationRow(
              text: notificationText(l10n, n),
              age: notificationAge(l10n, n.createdAt, now),
              kind: n.kind,
              unread: n.unread,
              onTap: () => _open(n),
            ),
            const SizedBox(height: DdSpace.s2),
          ],
        ],
    ];
  }
}
