import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/dd_colors.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/widgets/dd_message_state.dart';
import '../../../l10n/app_localizations.dart';
import '../../matching/data/matching_repository.dart';
import '../../matching/domain/matching.dart';
import '../../matching/presentation/duo_names.dart';
import '../../profile/data/profile_repository.dart';
import '../domain/chat.dart';
import 'chat_actions.dart';
import 'chat_controller.dart';
import 'widgets/chat_composer.dart';
import 'widgets/chat_header.dart';
import 'widgets/chat_items.dart';

/// D09 group chat: the four people of a match, in the color their duos mixed.
class ChatScreen extends ConsumerWidget {
  const ChatScreen({super.key, required this.matchId});

  final String matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final matches = ref.watch(myMatchesProvider);
    final match = matches.value?.where((m) => m.id == matchId).firstOrNull;

    Widget message(Widget child) => Scaffold(
      appBar: AppBar(),
      body: Padding(padding: const EdgeInsets.all(DdSpace.s5), child: child),
    );

    return switch (matches) {
      AsyncData() when match != null => _Chat(match: match),
      AsyncData() => message(DdMessageState(title: l10n.matchNotFound)),
      AsyncError(:final error, isLoading: false) => message(
        DdErrorState(error: error, onRetry: () => ref.invalidate(myMatchesProvider)),
      ),
      _ => const Scaffold(body: DdLoadingState()),
    };
  }
}

class _Chat extends ConsumerStatefulWidget {
  const _Chat({required this.match});

  final DuoMatch match;

  @override
  ConsumerState<_Chat> createState() => _ChatState();
}

class _ChatState extends ConsumerState<_Chat> {
  final _scroll = ScrollController();
  late final AppLifecycleListener _lifecycle;

  String get _matchId => widget.match.id;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => ref.read(chatThreadProvider(_matchId).notifier).catchUp());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _showFailure(Failure failure) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(failureMessage(AppLocalizations.of(context), failure))));
  }

  Future<bool> _send(String body) async {
    final failure = await ref.read(chatThreadProvider(_matchId).notifier).send(body);
    if (!mounted) return false;
    if (failure != null) {
      _showFailure(failure);
      return false;
    }
    if (_scroll.hasClients) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _scroll.jumpTo(0);
      } else {
        await _scroll.animateTo(0, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
      }
    }
    return true;
  }

  bool _onScroll(ScrollNotification notification) {
    // The list is reversed, so the oldest messages are at the far end.
    if (notification.metrics.extentAfter < 400) {
      ref.read(chatThreadProvider(_matchId).notifier).loadOlder().then((failure) {
        if (failure != null && mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).chatLoadOlderFailed)));
        }
      });
    }
    return false;
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed(RouteNames.inbox);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final match = widget.match;
    final thread = ref.watch(chatThreadProvider(_matchId));
    final myName = ref.watch(myProfileProvider).value?.firstName ?? '';

    final myColor = DdAppColors.byKey(match.myDuo.duo.color ?? DdAppColors.white.key);
    final theirColor = DdAppColors.byKey(match.theirDuo.color ?? DdAppColors.white.key);
    final mix = DdAppColors.byKey(match.mixColor);
    final friend = partnerName(l10n, match.myDuo);
    final theirNames = [for (final p in match.theirMembers) p.firstName];

    // Who's who: my duo on the right in my duo's color, theirs on the left in theirs.
    final senders = <String, ({String name, bool mine})>{
      match.myDuo.myId: (name: myName, mine: true),
      match.myDuo.partnerId: (name: friend, mine: true),
      for (final p in match.theirMembers) p.id: (name: p.firstName, mine: false),
    };
    final people = <ChatPerson>[
      (name: myName, color: myColor.color),
      (name: friend, color: myColor.color),
      for (final name in theirNames) (name: name, color: theirColor.color),
    ];
    final title = duoDisplayName(l10n, match.theirDuo.name, theirNames);
    final subtitle = switch (theirNames) {
      [final a, final b, ...] => l10n.chatFourNames(myName, friend, a, b),
      _ => [myName, friend, ...theirNames].join(', '),
    };

    return Scaffold(
      backgroundColor: mix.tint,
      body: Column(
        children: [
          ChatHeader(
            mix: mix.color,
            people: people,
            title: title,
            subtitle: subtitle,
            onBack: _back,
            onMore: () => openChatMenu(context, ref, match: match, title: title),
          ),
          Expanded(
            child: switch (thread) {
              AsyncData(:final value) => NotificationListener<ScrollNotification>(
                onNotification: _onScroll,
                child: _Messages(
                  state: value,
                  scroll: _scroll,
                  start: [
                    ColorPill(mine: myColor.color, theirs: theirColor.color, mixName: mix.name),
                    IcebreakerCard(prompt: icebreakerFor(l10n, _matchId), mix: mix.color),
                  ],
                  bubble: (message) {
                    final sender = senders[message.senderId];
                    final name = sender?.name ?? l10n.chatDeletedUser;
                    return MessageBubble(
                      name: name,
                      body: message.body,
                      color: switch (sender) {
                        (mine: true, name: _) => myColor.color,
                        (mine: false, name: _) => theirColor.color,
                        null => DdColors.surface,
                      },
                      mine: sender?.mine ?? false,
                      onLongPress: sender?.mine == true
                          ? null
                          : () => reportMessage(
                              context,
                              ref,
                              messageId: message.id,
                              senderName: name,
                              body: message.body,
                            ),
                    );
                  },
                ),
              ),
              AsyncError(error: ChatFailure(problem: ChatProblem.matchGone)) => Padding(
                padding: const EdgeInsets.all(DdSpace.s5),
                child: DdMessageState(title: l10n.matchNotFound),
              ),
              AsyncError(:final error, isLoading: false) => Padding(
                padding: const EdgeInsets.all(DdSpace.s5),
                child: DdErrorState(error: error, onRetry: () => ref.invalidate(chatThreadProvider(_matchId))),
              ),
              _ => const DdLoadingState(),
            },
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(DdSpace.s4, DdSpace.s2, DdSpace.s4, DdSpace.s3),
              child: ChatComposer(mix: mix.color, onSend: _send),
            ),
          ),
        ],
      ),
    );
  }
}

/// The messages, newest at the bottom. The color pill and icebreaker open the chat once its oldest message
/// is loaded.
class _Messages extends StatelessWidget {
  const _Messages({required this.state, required this.scroll, required this.start, required this.bubble});

  final ChatThreadState state;
  final ScrollController scroll;
  final List<Widget> start;
  final Widget Function(ChatMessage message) bubble;

  @override
  Widget build(BuildContext context) {
    final messages = state.messages;
    // Reversed list: index 0 is the newest message; the last item is the start of the chat.
    return ListView.separated(
      controller: scroll,
      reverse: true,
      padding: const EdgeInsets.all(DdSpace.s4),
      itemCount: messages.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: DdSpace.s3 - 2),
      itemBuilder: (context, index) {
        if (index < messages.length) return bubble(messages[messages.length - 1 - index]);
        if (state.hasOlder) {
          return const Padding(padding: EdgeInsets.all(DdSpace.s4), child: DdLoadingState());
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, w) in start.indexed) ...[if (i > 0) const SizedBox(height: DdSpace.s3 - 2), w],
          ],
        );
      },
    );
  }
}

/// The same icebreaker for everyone in a chat, picked from the match id.
String icebreakerFor(AppLocalizations l10n, String matchId) {
  final prompts = [
    l10n.chatIcebreaker1,
    l10n.chatIcebreaker2,
    l10n.chatIcebreaker3,
    l10n.chatIcebreaker4,
    l10n.chatIcebreaker5,
    l10n.chatIcebreaker6,
  ];
  return prompts[matchId.codeUnits.fold(0, (sum, unit) => sum + unit) % prompts.length];
}
