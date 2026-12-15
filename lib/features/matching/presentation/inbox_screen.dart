import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/router/routes.dart';
import '../../../core/telemetry/analytics.dart';
import '../../../core/theme/dd_colors.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/theme/dd_typography.dart';
import '../../../core/widgets/dd_message_state.dart';
import '../../../l10n/app_localizations.dart';
import '../../chat/data/chat_repository.dart';
import '../../chat/domain/chat.dart';
import '../../duos/data/duos_repository.dart';
import '../../duos/domain/duo.dart';
import '../../duos/presentation/widgets/avatar_pair.dart';
import '../../notifications/presentation/notifications_providers.dart';
import '../../notifications/presentation/widgets/notifications_bell.dart';
import '../../profile/data/profile_repository.dart';
import '../data/matching_repository.dart';
import '../domain/matching.dart';
import 'duo_names.dart';
import 'widgets/inbox_rows.dart';
import 'widgets/veto_card.dart';

/// D07 Inbox: likes waiting for my OK, likes waiting on my friend or the other duo, and matches.
class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key, this.now});

  /// Fixed clock for tests; the real time otherwise.
  final DateTime Function()? now;

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  late final _lifecycle = AppLifecycleListener(onResume: _refresh);
  final _busy = <String>{};

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref
      ..invalidate(myLikesProvider)
      ..invalidate(myMatchesProvider)
      ..invalidate(myChatsProvider)
      ..invalidate(myNotificationsProvider);
    await Future.wait([ref.read(myLikesProvider.future), ref.read(myMatchesProvider.future)]);
  }

  Future<void> _openNotifications() async {
    await context.pushNamed(RouteNames.notifications);
    // Opening them marked them read: clear the bell's dot.
    if (mounted) ref.invalidate(myNotificationsProvider);
  }

  Future<void> _openChat(String matchId) async {
    await context.pushNamed(RouteNames.chat, pathParameters: {'matchId': matchId});
    // Reading the chat cleared its unread dot.
    if (mounted) ref.invalidate(myChatsProvider);
  }

  Future<void> _decide(DuoLike like, {required bool approve}) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(matchingRepositoryProvider);
    final analytics = ref.read(analyticsProvider);
    setState(() => _busy.add(like.likeId));
    String? message;
    String? matchId;
    try {
      if (approve) {
        matchId = await repo.approve(like.likeId);
        analytics.track(AnalyticsEvent.likeApproved);
        message = matchId == null ? l10n.inboxApproved : null;
      } else {
        await repo.veto(like.likeId);
        analytics.track(AnalyticsEvent.likeVetoed);
        message = l10n.inboxVetoed;
      }
    } on Failure catch (failure) {
      message = failureMessage(l10n, failure);
    }
    if (!mounted) return;
    setState(() => _busy.remove(like.likeId));
    ref
      ..invalidate(myLikesProvider)
      ..invalidate(myMatchesProvider);
    if (message != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
    if (matchId != null) await context.pushNamed(RouteNames.match, pathParameters: {'matchId': matchId});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final likes = ref.watch(myLikesProvider);
    final matches = ref.watch(myMatchesProvider);
    final duos = ref.watch(myDuosProvider).value ?? const <MyDuo>[];
    final myName = ref.watch(myProfileProvider).value?.firstName ?? '';
    // Chat previews are extra: without them the rows still show and open the chat.
    final chats = {for (final c in ref.watch(myChatsProvider).value ?? const <ChatSummary>[]) c.matchId: c};

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: DdSpace.s5, vertical: DdSpace.s4),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(header: true, child: Text(l10n.inboxTitle, style: DdText.h2)),
                  ),
                  NotificationsBell(onTap: _openNotifications),
                ],
              ),
              const SizedBox(height: DdSpace.s2),
              ...switch ((likes, matches)) {
                (AsyncData(value: final l), AsyncData(value: final m)) when l.isEmpty && m.isEmpty => [
                  const SizedBox(height: DdSpace.s3),
                  DdMessageState(title: l10n.inboxEmptyTitle, body: l10n.inboxEmptyBody),
                ],
                (AsyncData(value: final l), AsyncData(value: final m)) => _sections(l10n, l, m, duos, myName, chats),
                (AsyncError(:final error, isLoading: false), _) ||
                (_, AsyncError(:final error, isLoading: false)) => [DdErrorState(error: error, onRetry: _refresh)],
                _ => [const DdLoadingState()],
              },
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _sections(
    AppLocalizations l10n,
    List<DuoLike> likes,
    List<DuoMatch> matches,
    List<MyDuo> duos,
    String myName,
    Map<String, ChatSummary> chats,
  ) {
    final now = widget.now?.call() ?? DateTime.now();
    final myId = duos.firstOrNull?.myId;
    final byId = {for (final d in duos) d.duo.id: d};
    final needsMe = <(DuoLike, MyDuo)>[];
    final onFriend = <(DuoLike, MyDuo)>[];
    final onThem = <(DuoLike, MyDuo)>[];
    for (final like in likes) {
      final mine = byId[like.fromDuo];
      if (mine == null) continue;
      if (myId != null && like.waitsForMe(myId, now)) {
        needsMe.add((like, mine));
      } else if (like.status == LikeStatus.pendingVeto && like.vetoDeadline.isAfter(now)) {
        onFriend.add((like, mine));
      } else {
        onThem.add((like, mine));
      }
    }

    String theirName(DuoLike like) =>
        duoDisplayName(l10n, like.toDuoName, [for (final m in like.toDuoMembers) m.firstName]);
    (String, String) initials(List<String> names) =>
        (initialOf(names.firstOrNull), initialOf(names.length > 1 ? names[1] : null));
    DdAppColor appColor(String? key) => DdAppColors.byKey(key ?? DdAppColors.white.key);
    Color colorOf(String? key) => appColor(key).color;

    return [
      if (needsMe.isNotEmpty) InboxHeading(l10n.inboxNeedsYourOk),
      for (final (like, mine) in needsMe)
        Padding(
          padding: const EdgeInsets.only(bottom: DdSpace.s3),
          child: VetoCard(
            myDuoName: myDuoDisplayName(l10n, mine, myName),
            myDuoColor: colorOf(mine.duo.color),
            friendName: partnerName(l10n, mine),
            theirName: theirName(like),
            theirInitials: initials([for (final m in like.toDuoMembers) m.firstName]),
            theirColor: appColor(like.toDuoColor),
            hoursLeft: like.hoursLeft(now),
            busy: _busy.contains(like.likeId),
            onVeto: () => _decide(like, approve: false),
            onApprove: () => _decide(like, approve: true),
          ),
        ),
      if (onFriend.isNotEmpty) InboxHeading(l10n.inboxWaitingOnFriend),
      for (final (like, mine) in onFriend)
        WaitingRow(
          color: colorOf(like.toDuoColor),
          text: l10n.inboxYouLiked(
            theirName(like),
            myDuoDisplayName(l10n, mine, myName),
            partnerName(l10n, mine),
            like.hoursLeft(now),
          ),
        ),
      if (onThem.isNotEmpty) InboxHeading(l10n.inboxWaitingOnThem),
      for (final (like, mine) in onThem)
        WaitingRow(
          color: colorOf(like.toDuoColor),
          text: l10n.inboxLikedAs(theirName(like), myDuoDisplayName(l10n, mine, myName)),
        ),
      if (matches.isNotEmpty) InboxHeading(l10n.inboxMatches),
      for (final match in _byActivity(matches, chats))
        MatchRow(
          myInitials: initials([myName, partnerName(l10n, match.myDuo)]),
          theirInitials: initials([for (final p in match.theirMembers) p.firstName]),
          myColor: appColor(match.myDuo.duo.color),
          theirColor: appColor(match.theirDuo.color),
          title: duoDisplayName(l10n, match.theirDuo.name, [for (final p in match.theirMembers) p.firstName]),
          preview: _preview(l10n, match, chats[match.id], myName),
          subtitle: l10n.inboxMatchedAs(myDuoDisplayName(l10n, match.myDuo, myName)),
          unreadLabel: switch (chats[match.id]?.unreadCount) {
            final count? when count > 0 => l10n.inboxUnread(count),
            _ => null,
          },
          onTap: () => _openChat(match.id),
        ),
    ];
  }

  /// Chats with the newest activity first; a match with no messages counts from when it was made.
  List<DuoMatch> _byActivity(List<DuoMatch> matches, Map<String, ChatSummary> chats) {
    DateTime activity(DuoMatch m) => chats[m.id]?.lastAt ?? m.createdAt;
    return [...matches]..sort((a, b) => activity(b).compareTo(activity(a)));
  }

  /// "Rio: Saturday works?" or, before anyone has written, "New match. Say hi!".
  String _preview(AppLocalizations l10n, DuoMatch match, ChatSummary? chat, String myName) {
    final body = chat?.lastBody;
    if (chat == null || body == null) return l10n.inboxChatNew;
    final sender = switch (chat.lastSenderId) {
      final id when id == match.myDuo.myId => myName,
      final id when id == match.myDuo.partnerId => partnerName(l10n, match.myDuo),
      final id => match.theirMembers.where((p) => p.id == id).firstOrNull?.firstName ?? l10n.chatDeletedUser,
    };
    return l10n.inboxChatPreview(sender, body);
  }
}
