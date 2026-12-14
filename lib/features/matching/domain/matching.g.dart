// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'matching.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DuoMember _$DuoMemberFromJson(Map<String, dynamic> json) => _DuoMember(
  firstName: json['first_name'] as String,
  photo: json['photo'] as String?,
  age: (json['age'] as num?)?.toInt(),
  pronouns: (json['pronouns'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const <String>[],
  bio: json['bio'] as String?,
  city: json['city'] as String?,
);

Map<String, dynamic> _$DuoMemberToJson(_DuoMember instance) => <String, dynamic>{
  'first_name': instance.firstName,
  'photo': instance.photo,
  'age': instance.age,
  'pronouns': instance.pronouns,
  'bio': instance.bio,
  'city': instance.city,
};

_DiscoverDuo _$DiscoverDuoFromJson(Map<String, dynamic> json) => _DiscoverDuo(
  duoId: json['duo_id'] as String,
  duoName: json['duo_name'] as String?,
  color: json['color'] as String,
  groupHangOk: json['group_hang_ok'] as bool? ?? false,
  distanceMiles: (json['distance_miles'] as num?)?.toInt(),
  members:
      (json['members'] as List<dynamic>?)?.map((e) => DuoMember.fromJson(e as Map<String, dynamic>)).toList() ??
      const <DuoMember>[],
);

Map<String, dynamic> _$DiscoverDuoToJson(_DiscoverDuo instance) => <String, dynamic>{
  'duo_id': instance.duoId,
  'duo_name': instance.duoName,
  'color': instance.color,
  'group_hang_ok': instance.groupHangOk,
  'distance_miles': instance.distanceMiles,
  'members': instance.members.map((e) => e.toJson()).toList(),
};

_DuoLike _$DuoLikeFromJson(Map<String, dynamic> json) => _DuoLike(
  likeId: json['like_id'] as String,
  fromDuo: json['from_duo'] as String,
  likedBy: json['liked_by'] as String,
  status: $enumDecode(_$LikeStatusEnumMap, json['status']),
  vetoDeadline: DateTime.parse(json['veto_deadline'] as String),
  createdAt: DateTime.parse(json['created_at'] as String),
  toDuo: json['to_duo'] as String,
  toDuoName: json['to_duo_name'] as String?,
  toDuoColor: json['to_duo_color'] as String,
  toDuoMembers:
      (json['to_duo_members'] as List<dynamic>?)?.map((e) => DuoMember.fromJson(e as Map<String, dynamic>)).toList() ??
      const <DuoMember>[],
);

Map<String, dynamic> _$DuoLikeToJson(_DuoLike instance) => <String, dynamic>{
  'like_id': instance.likeId,
  'from_duo': instance.fromDuo,
  'liked_by': instance.likedBy,
  'status': _$LikeStatusEnumMap[instance.status]!,
  'veto_deadline': instance.vetoDeadline.toIso8601String(),
  'created_at': instance.createdAt.toIso8601String(),
  'to_duo': instance.toDuo,
  'to_duo_name': instance.toDuoName,
  'to_duo_color': instance.toDuoColor,
  'to_duo_members': instance.toDuoMembers.map((e) => e.toJson()).toList(),
};

const _$LikeStatusEnumMap = {LikeStatus.pendingVeto: 'pending_veto', LikeStatus.active: 'active'};
