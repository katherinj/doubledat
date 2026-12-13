// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'duo.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Duo _$DuoFromJson(Map<String, dynamic> json) => _Duo(
  id: json['id'] as String,
  memberA: json['member_a'] as String,
  memberB: json['member_b'] as String,
  invitedBy: json['invited_by'] as String,
  name: json['name'] as String?,
  color: json['color'] as String?,
  status: $enumDecode(_$DuoStatusEnumMap, json['status']),
  groupHangOk: json['group_hang_ok'] as bool? ?? false,
);

Map<String, dynamic> _$DuoToJson(_Duo instance) => <String, dynamic>{
  'id': instance.id,
  'member_a': instance.memberA,
  'member_b': instance.memberB,
  'invited_by': instance.invitedBy,
  'name': instance.name,
  'color': instance.color,
  'status': _$DuoStatusEnumMap[instance.status]!,
  'group_hang_ok': instance.groupHangOk,
};

const _$DuoStatusEnumMap = {
  DuoStatus.pending: 'pending',
  DuoStatus.active: 'active',
  DuoStatus.paused: 'paused',
  DuoStatus.dissolved: 'dissolved',
};

_DuoInvite _$DuoInviteFromJson(Map<String, dynamic> json) => _DuoInvite(
  inviteId: json['invite_id'] as String,
  code: json['code'] as String,
  expiresAt: DateTime.parse(json['expires_at'] as String),
);

Map<String, dynamic> _$DuoInviteToJson(_DuoInvite instance) => <String, dynamic>{
  'invite_id': instance.inviteId,
  'code': instance.code,
  'expires_at': instance.expiresAt.toIso8601String(),
};

_UnlockedColor _$UnlockedColorFromJson(Map<String, dynamic> json) =>
    _UnlockedColor(color: json['color'] as String, sourceDuo: json['source_duo'] as String?);

Map<String, dynamic> _$UnlockedColorToJson(_UnlockedColor instance) => <String, dynamic>{
  'color': instance.color,
  'source_duo': instance.sourceDuo,
};
