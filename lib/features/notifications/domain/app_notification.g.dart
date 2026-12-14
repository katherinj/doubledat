// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_notification.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NotificationData _$NotificationDataFromJson(Map<String, dynamic> json) => _NotificationData(
  duoName: json['duo_name'] as String?,
  names: (json['names'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const <String>[],
  actor: json['actor'] as String?,
  mixColor: json['mix_color'] as String?,
  newColor: json['new_color'] as bool? ?? false,
);

Map<String, dynamic> _$NotificationDataToJson(_NotificationData instance) => <String, dynamic>{
  'duo_name': instance.duoName,
  'names': instance.names,
  'actor': instance.actor,
  'mix_color': instance.mixColor,
  'new_color': instance.newColor,
};

_AppNotification _$AppNotificationFromJson(Map<String, dynamic> json) => _AppNotification(
  id: json['id'] as String,
  kind: $enumDecode(_$NotificationKindEnumMap, json['kind']),
  duoId: json['duo_id'] as String,
  likeId: json['like_id'] as String?,
  matchId: json['match_id'] as String?,
  data: json['data'] == null
      ? const NotificationData()
      : NotificationData.fromJson(json['data'] as Map<String, dynamic>),
  createdAt: DateTime.parse(json['created_at'] as String),
  readAt: json['read_at'] == null ? null : DateTime.parse(json['read_at'] as String),
);

Map<String, dynamic> _$AppNotificationToJson(_AppNotification instance) => <String, dynamic>{
  'id': instance.id,
  'kind': _$NotificationKindEnumMap[instance.kind]!,
  'duo_id': instance.duoId,
  'like_id': instance.likeId,
  'match_id': instance.matchId,
  'data': instance.data.toJson(),
  'created_at': instance.createdAt.toIso8601String(),
  'read_at': instance.readAt?.toIso8601String(),
};

const _$NotificationKindEnumMap = {
  NotificationKind.likeToVeto: 'like_to_veto',
  NotificationKind.likeVetoed: 'like_vetoed',
  NotificationKind.match: 'match',
  NotificationKind.message: 'message',
};
