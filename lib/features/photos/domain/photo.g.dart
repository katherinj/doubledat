// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'photo.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Photo _$PhotoFromJson(Map<String, dynamic> json) => _Photo(
  id: json['id'] as String,
  path: json['path'] as String,
  position: (json['position'] as num).toInt(),
  status: $enumDecode(_$PhotoStatusEnumMap, json['status']),
);

Map<String, dynamic> _$PhotoToJson(_Photo instance) => <String, dynamic>{
  'id': instance.id,
  'path': instance.path,
  'position': instance.position,
  'status': _$PhotoStatusEnumMap[instance.status]!,
};

const _$PhotoStatusEnumMap = {
  PhotoStatus.pending: 'pending',
  PhotoStatus.approved: 'approved',
  PhotoStatus.rejected: 'rejected',
};
