// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Profile _$ProfileFromJson(Map<String, dynamic> json) => _Profile(
  id: json['id'] as String,
  firstName: json['first_name'] as String,
  pronouns: (json['pronouns'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const <String>[],
  genderIdentity: (json['gender_identity'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const <String>[],
  interestedIn: (json['interested_in'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const <String>[],
  ageMin: (json['age_min'] as num?)?.toInt() ?? 18,
  ageMax: (json['age_max'] as num?)?.toInt() ?? 99,
  bio: json['bio'] as String?,
  city: json['city'] as String?,
  backgroundColor: json['background_color'] as String? ?? 'white',
  showOrientation: json['show_orientation'] as bool? ?? false,
);

Map<String, dynamic> _$ProfileToJson(_Profile instance) => <String, dynamic>{
  'id': instance.id,
  'first_name': instance.firstName,
  'pronouns': instance.pronouns,
  'gender_identity': instance.genderIdentity,
  'interested_in': instance.interestedIn,
  'age_min': instance.ageMin,
  'age_max': instance.ageMax,
  'bio': instance.bio,
  'city': instance.city,
  'background_color': instance.backgroundColor,
  'show_orientation': instance.showOrientation,
};
