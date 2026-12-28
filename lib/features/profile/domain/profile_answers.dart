import 'package:freezed_annotation/freezed_annotation.dart';

import '../../location/data/device_location.dart';
import '../../location/domain/discovery_settings.dart';
import 'profile.dart';

part 'profile_answers.freezed.dart';

/// Everything someone answers about themselves, while signing up (`set_up_profile`) or editing (`edit_profile`).
@freezed
abstract class ProfileAnswers with _$ProfileAnswers {
  const factory ProfileAnswers({
    @Default('') String firstName,

    /// Asked only at sign-up: it can't be changed afterwards.
    DateTime? birthdate,
    @Default(<String>[]) List<String> pronouns,
    @Default(<String>[]) List<String> genderIdentity,
    @Default(true) bool showGender,

    /// Null only for someone who signed up before it was asked.
    int? heightCm,
    @Default('') String city,

    /// Where [city] is. Null until it's looked up, and when editing without changing the city.
    Coordinates? coordinates,
    @Default(<LifestyleTopic, String>{}) Map<LifestyleTopic, String> lifestyle,
    @Default(<String>[]) List<String> interests,
    @Default(<PromptAnswer>[]) List<PromptAnswer> prompts,
    @Default(<String>[]) List<String> interestedIn,
    @Default(25) int ageMin,
    @Default(34) int ageMax,
    @Default(25) int maxDistanceMiles,
    @Default(true) bool lookFarther,
    String? lookingFor,
    @Default('') String bio,
  }) = _ProfileAnswers;

  /// My saved answers, to edit.
  factory ProfileAnswers.from(Profile profile, DiscoverySettings settings) => ProfileAnswers(
    firstName: profile.firstName,
    pronouns: profile.pronouns,
    genderIdentity: profile.genderIdentity,
    showGender: profile.showGender,
    heightCm: profile.heightCm,
    city: profile.city ?? '',
    lifestyle: {
      LifestyleTopic.drinking: ?profile.drinking,
      LifestyleTopic.smoking: ?profile.smoking,
      LifestyleTopic.cannabis: ?profile.cannabis,
      LifestyleTopic.exercise: ?profile.exercise,
      LifestyleTopic.kids: ?profile.kids,
    },
    interests: profile.interests,
    prompts: profile.prompts,
    interestedIn: profile.interestedIn,
    ageMin: profile.ageMin,
    ageMax: profile.ageMax,
    maxDistanceMiles: settings.maxDistanceMiles,
    lookFarther: settings.lookFarther,
    lookingFor: settings.lookingFor,
    bio: profile.bio ?? '',
  );
}

/// Changes the latest answers, so two quick changes can't overwrite each other.
typedef UpdateAnswers = void Function(ProfileAnswers Function(ProfileAnswers answers) change);
