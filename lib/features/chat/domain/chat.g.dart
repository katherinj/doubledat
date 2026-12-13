// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChatMessage _$ChatMessageFromJson(Map<String, dynamic> json) => _ChatMessage(
  id: (json['id'] as num).toInt(),
  matchId: json['match_id'] as String,
  senderId: json['sender_id'] as String,
  body: json['body'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$ChatMessageToJson(_ChatMessage instance) => <String, dynamic>{
  'id': instance.id,
  'match_id': instance.matchId,
  'sender_id': instance.senderId,
  'body': instance.body,
  'created_at': instance.createdAt.toIso8601String(),
};

_ChatSummary _$ChatSummaryFromJson(Map<String, dynamic> json) => _ChatSummary(
  matchId: json['match_id'] as String,
  lastMessageId: (json['last_message_id'] as num?)?.toInt(),
  lastSenderId: json['last_sender_id'] as String?,
  lastBody: json['last_body'] as String?,
  lastAt: json['last_at'] == null ? null : DateTime.parse(json['last_at'] as String),
  unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$ChatSummaryToJson(_ChatSummary instance) => <String, dynamic>{
  'match_id': instance.matchId,
  'last_message_id': instance.lastMessageId,
  'last_sender_id': instance.lastSenderId,
  'last_body': instance.lastBody,
  'last_at': instance.lastAt?.toIso8601String(),
  'unread_count': instance.unreadCount,
};
