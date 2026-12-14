import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat.freezed.dart';
part 'chat.g.dart';

/// One message in a match's group chat (a row of `public.messages`).
@freezed
abstract class ChatMessage with _$ChatMessage {
  const factory ChatMessage({
    required int id,
    required String matchId,
    required String senderId,
    required String body,
    required DateTime createdAt,
  }) = _ChatMessage;

  factory ChatMessage.fromJson(Map<String, Object?> json) => _$ChatMessageFromJson(json);
}

/// A chat in the Inbox (a row of `my_chats`): its newest message, if any, and what I haven't read.
@freezed
abstract class ChatSummary with _$ChatSummary {
  const factory ChatSummary({
    required String matchId,
    int? lastMessageId,
    String? lastSenderId,
    String? lastBody,
    DateTime? lastAt,
    @Default(0) int unreadCount,
  }) = _ChatSummary;

  factory ChatSummary.fromJson(Map<String, Object?> json) => _$ChatSummaryFromJson(json);
}
