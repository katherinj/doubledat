// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'discovery_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DiscoverySettings _$DiscoverySettingsFromJson(Map<String, dynamic> json) => _DiscoverySettings(
  hasLocation: json['has_location'] as bool? ?? false,
  maxDistanceMiles: (json['max_distance_miles'] as num?)?.toInt() ?? 25,
  lookFarther: json['look_farther'] as bool? ?? false,
  lookingFor: json['looking_for'] as String?,
);

Map<String, dynamic> _$DiscoverySettingsToJson(_DiscoverySettings instance) => <String, dynamic>{
  'has_location': instance.hasLocation,
  'max_distance_miles': instance.maxDistanceMiles,
  'look_farther': instance.lookFarther,
  'looking_for': instance.lookingFor,
};
