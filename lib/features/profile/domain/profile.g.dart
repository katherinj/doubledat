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
  showGender: json['show_gender'] as bool? ?? true,
  interestedIn: (json['interested_in'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const <String>[],
  ageMin: (json['age_min'] as num?)?.toInt() ?? 18,
  ageMax: (json['age_max'] as num?)?.toInt() ?? 99,
  bio: json['bio'] as String?,
  city: json['city'] as String?,
  heightCm: (json['height_cm'] as num?)?.toInt(),
  drinking: json['drinking'] as String?,
  smoking: json['smoking'] as String?,
  cannabis: json['cannabis'] as String?,
  exercise: json['exercise'] as String?,
  kids: json['kids'] as String?,
  interests: (json['interests'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const <String>[],
  prompts:
      (json['prompts'] as List<dynamic>?)?.map((e) => PromptAnswer.fromJson(e as Map<String, dynamic>)).toList() ??
      const <PromptAnswer>[],
  backgroundColor: json['background_color'] as String? ?? 'white',
  showOrientation: json['show_orientation'] as bool? ?? false,
);

Map<String, dynamic> _$ProfileToJson(_Profile instance) => <String, dynamic>{
  'id': instance.id,
  'first_name': instance.firstName,
  'pronouns': instance.pronouns,
  'gender_identity': instance.genderIdentity,
  'show_gender': instance.showGender,
  'interested_in': instance.interestedIn,
  'age_min': instance.ageMin,
  'age_max': instance.ageMax,
  'bio': instance.bio,
  'city': instance.city,
  'height_cm': instance.heightCm,
  'drinking': instance.drinking,
  'smoking': instance.smoking,
  'cannabis': instance.cannabis,
  'exercise': instance.exercise,
  'kids': instance.kids,
  'interests': instance.interests,
  'prompts': instance.prompts.map((e) => e.toJson()).toList(),
  'background_color': instance.backgroundColor,
  'show_orientation': instance.showOrientation,
};

_PromptAnswer _$PromptAnswerFromJson(Map<String, dynamic> json) =>
    _PromptAnswer(prompt: json['prompt'] as String, answer: json['answer'] as String);

Map<String, dynamic> _$PromptAnswerToJson(_PromptAnswer instance) => <String, dynamic>{
  'prompt': instance.prompt,
  'answer': instance.answer,
};
