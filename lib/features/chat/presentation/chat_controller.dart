import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/failure.dart';
import '../../../core/telemetry/analytics.dart';
import '../data/chat_repository.dart';
import '../domain/chat.dart';

part 'chat_controller.g.dart';

/// What the chat screen shows: messages oldest first, and whether older ones can still be loaded.
class ChatThreadState {
  const ChatThreadState({required this.messages, required this.hasOlder, this.loadingOlder = false});

  final List<ChatMessage> messages;
  final bool hasOlder;
  final bool loadingOlder;

  ChatThreadState copyWith({List<ChatMessage>? messages, bool? hasOlder, bool? loadingOlder}) => ChatThreadState(
    messages: messages ?? this.messages,
    hasOlder: hasOlder ?? this.hasOlder,
    loadingOlder: loadingOlder ?? this.loadingOlder,
  );
}

/// Adds [incoming] to [current] without duplicates (my own message arrives from send() and from Realtime),
/// in send order.
List<ChatMessage> mergeMessages(List<ChatMessage> current, Iterable<ChatMessage> incoming) {
  final byId = {for (final m in current) m.id: m, for (final m in incoming) m.id: m};
  return byId.values.toList()..sort((a, b) => a.id.compareTo(b.id));
}

/// One open chat. Lives while the chat screen is open: it listens for new messages, and everything it shows
/// counts as read.
@riverpod
class ChatThread extends _$ChatThread {
  final _arrivedWhileLoading = <ChatMessage>[];
  var _readUpTo = 0;

  @override
  Future<ChatThreadState> build(String matchId) async {
    final repo = ref.watch(chatRepositoryProvider);
    final subscription = repo.newMessages(matchId).listen(_onNew);
    ref.onDispose(subscription.cancel);

    final page = await repo.fetchPage(matchId);
    final messages = mergeMessages(page, _arrivedWhileLoading);
    _arrivedWhileLoading.clear();
    _markRead(messages);
    return ChatThreadState(messages: messages, hasOlder: page.length == chatPageSize);
  }

  void _onNew(ChatMessage message) {
    if (!ref.mounted) return;
    final current = state.value;
    if (current == null) {
      _arrivedWhileLoading.add(message);
      return;
    }
    final messages = mergeMessages(current.messages, [message]);
    state = AsyncData(current.copyWith(messages: messages));
    _markRead(messages);
  }

  /// Loads the page before the oldest message shown. Returns a failure to show, or null.
  Future<Failure?> loadOlder() async {
    final current = state.value;
    if (current == null || !current.hasOlder || current.loadingOlder || current.messages.isEmpty) return null;
    state = AsyncData(current.copyWith(loadingOlder: true));
    try {
      final page = await ref.read(chatRepositoryProvider).fetchPage(matchId, beforeId: current.messages.first.id);
      if (!ref.mounted) return null;
      final latest = state.value ?? current;
      state = AsyncData(
        latest.copyWith(
          messages: mergeMessages(latest.messages, page),
          hasOlder: page.length == chatPageSize,
          loadingOlder: false,
        ),
      );
      return null;
    } on Failure catch (failure) {
      if (ref.mounted) state = AsyncData((state.value ?? current).copyWith(loadingOlder: false));
      return failure;
    }
  }

  /// Sends [body]. Returns a failure to show (the text stays in the box), or null once it's sent.
  Future<Failure?> send(String body) async {
    try {
      final sent = await ref.read(chatRepositoryProvider).send(matchId, body);
      ref.read(analyticsProvider).track(AnalyticsEvent.messageSent);
      _onNew(sent);
      return null;
    } on Failure catch (failure) {
      return failure;
    }
  }

  /// Catches up on anything missed while the app was in the background.
  Future<void> catchUp() async {
    final current = state.value;
    if (current == null) return;
    try {
      final page = await ref.read(chatRepositoryProvider).fetchPage(matchId);
      if (!ref.mounted) return;
      final latest = state.value ?? current;
      final messages = mergeMessages(latest.messages, page);
      state = AsyncData(latest.copyWith(messages: messages));
      _markRead(messages);
    } on Failure {
      // The next message or reopening the chat tries again; what's on screen stays.
    }
  }

  void _markRead(List<ChatMessage> messages) {
    final newest = messages.lastOrNull?.id ?? 0;
    if (newest <= _readUpTo) return;
    _readUpTo = newest;
    unawaited(
      ref.read(chatRepositoryProvider).markRead(matchId, newest).catchError((Object _) {
        // Unread dots are a nicety: if this fails, the chat simply shows as unread until it's opened again.
      }),
    );
  }
}
