import 'dart:async';
import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../../../core/telemetry/error_reporter.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/chat.dart';

part 'chat_repository.g.dart';

/// Messages load 50 at a time, newest first (DD-TDD-001 section 8, "History").
const chatPageSize = 50;

abstract interface class ChatRepository {
  /// Up to [chatPageSize] messages older than [beforeId] (or the newest ones), oldest first.
  Future<List<ChatMessage>> fetchPage(String matchId, {int? beforeId});

  /// New messages in the chat as they arrive, including my own. Cancel the subscription to stop listening.
  Stream<ChatMessage> newMessages(String matchId);

  /// Sends a message (`send_message`) and returns it as stored.
  Future<ChatMessage> send(String matchId, String body);

  /// Records that I've read the chat up to [messageId] (`mark_chat_read`).
  Future<void> markRead(String matchId, int messageId);

  /// My active chats with their newest message and unread count (`my_chats`).
  Future<List<ChatSummary>> fetchChats();
}

class SupabaseChatRepository implements ChatRepository {
  SupabaseChatRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<ChatMessage>> fetchPage(String matchId, {int? beforeId}) => _guard(() async {
    var query = _client.from('messages').select('id, match_id, sender_id, body, created_at').eq('match_id', matchId);
    if (beforeId != null) query = query.lt('id', beforeId);
    final rows = await query.order('id', ascending: false).limit(chatPageSize);
    return [for (final row in rows.reversed) ChatMessage.fromJson(row)];
  });

  @override
  Stream<ChatMessage> newMessages(String matchId) {
    late final StreamController<ChatMessage> controller;
    RealtimeChannel? channel;
    controller = StreamController<ChatMessage>(
      onListen: () {
        channel = _client
            .channel('chat:$matchId')
            .onPostgresChanges(
              event: PostgresChangeEvent.insert,
              schema: 'public',
              table: 'messages',
              filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'match_id', value: matchId),
              callback: (payload) {
                final row = payload.newRecord;
                // Realtime sends the full row; deleted rows are never readable, so they're never sent.
                if (row['deleted_at'] == null) controller.add(ChatMessage.fromJson(row));
              },
            )
            .subscribe();
      },
      onCancel: () async {
        if (channel case final channel?) await _client.removeChannel(channel);
      },
    );
    return controller.stream;
  }

  @override
  Future<ChatMessage> send(String matchId, String body) => _guard(() async {
    final row = await _client.rpc<Map<String, dynamic>>(
      'send_message',
      params: {'p_match_id': matchId, 'p_body': body},
    );
    return ChatMessage.fromJson(row);
  });

  @override
  Future<void> markRead(String matchId, int messageId) =>
      _guard(() => _client.rpc<void>('mark_chat_read', params: {'p_match_id': matchId, 'p_message_id': messageId}));

  @override
  Future<List<ChatSummary>> fetchChats() => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>('my_chats');
    return [for (final row in rows) ChatSummary.fromJson(Map<String, Object?>.from(row as Map))];
  });

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on Failure {
      rethrow;
    } on PostgrestException catch (e) {
      throw mapChatException(e);
    } on SocketException {
      throw const NetworkFailure();
    } on AuthException {
      throw const NotSignedInFailure();
    }
  }
}

/// Converts a chat RPC error into a typed failure. The messages are the guard messages raised in
/// supabase/migrations/20261214000000_group_chat.sql.
Failure mapChatException(PostgrestException e) => switch ((e.code, e.message)) {
  ('42501', 'match not found') => const ChatFailure(ChatProblem.matchGone),
  ('42501', _) => const NotSignedInFailure(),
  ('22023', _) => const ChatFailure(ChatProblem.invalidMessage),
  ('54000', _) => const ChatFailure(ChatProblem.slowDown),
  _ => unexpected(e),
};

@Riverpod(keepAlive: true)
ChatRepository chatRepository(Ref ref) => SupabaseChatRepository(Supabase.instance.client);

/// My active chats for the Inbox; empty when signed out.
@riverpod
Future<List<ChatSummary>> myChats(Ref ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId == null) return const [];
  return ref.watch(chatRepositoryProvider).fetchChats();
}
