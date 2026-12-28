import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile.freezed.dart';
part 'profile.g.dart';

/// The columns of `public.profiles` anyone allowed to see a row may read. The server refuses the others, such as
/// gender and who someone wants to meet; my own come from `my_profile`.
const sharedProfileColumns =
    'id, first_name, pronouns, bio, city, background_color, height_cm, drinking, smoking, cannabis, exercise, kids, '
    'interests, prompts';

/// A person's profile. Mine (from `my_profile`) has every field; other people's have only [sharedProfileColumns].
/// Birthdate, orientation, location and what someone is looking for are never part of this model.
@freezed
abstract class Profile with _$Profile {
  const factory Profile({
    required String id,
    required String firstName,
    @Default(<String>[]) List<String> pronouns,
    @Default(<String>[]) List<String> genderIdentity,
    @Default(true) bool showGender,
    @Default(<String>[]) List<String> interestedIn,
    @Default(18) int ageMin,
    @Default(99) int ageMax,
    String? bio,
    String? city,
    int? heightCm,
    String? drinking,
    String? smoking,
    String? cannabis,
    String? exercise,
    String? kids,
    @Default(<String>[]) List<String> interests,
    @Default(<PromptAnswer>[]) List<PromptAnswer> prompts,
    @Default('white') String backgroundColor,
    @Default(false) bool showOrientation,
  }) = _Profile;

  factory Profile.fromJson(Map<String, Object?> json) => _$ProfileFromJson(json);
}

/// A prompt someone answered: [prompt] is one of [promptKeys].
@freezed
abstract class PromptAnswer with _$PromptAnswer {
  const factory PromptAnswer({required String prompt, required String answer}) = _PromptAnswer;

  factory PromptAnswer.fromJson(Map<String, Object?> json) => _$PromptAnswerFromJson(json);
}

/// Values stored in `gender_identity` and `interested_in` for the preset choices.
/// Self-described identities are stored as typed.
abstract final class GenderKeys {
  static const woman = 'woman';
  static const man = 'man';
  static const nonbinary = 'nonbinary';
  static const all = [woman, man, nonbinary];
}

/// The lifestyle questions and their answers, as `public.profiles` stores them.
enum LifestyleTopic {
  drinking(['yes', 'socially', 'no']),
  smoking(['yes', 'sometimes', 'no']),
  cannabis(['yes', 'sometimes', 'no']),
  exercise(['often', 'sometimes', 'rarely']),
  kids(['have', 'want', 'not_sure']);

  const LifestyleTopic(this.choices);

  final List<String> choices;
}

/// Interests someone can pick, as the server lists them.
const interestKeys = [
  'brunch', 'trivia', 'karaoke', 'hiking', 'concerts', 'wine_bars', 'bowling', 'mini_golf', 'cooking', //
  'gaming', 'dancing', 'coffee', 'beach', 'comedy', 'road_trips', 'thrifting', 'yoga', 'sports',
];
const maxInterests = 5;

/// Prompts someone can answer, as the server lists them.
const promptKeys = [
  'ideal_double_date', 'friend_describes_me', 'duo_known_for', 'go_to_karaoke', 'never_say_no', //
  'best_story', 'perfect_sunday', 'hidden_talent', 'win_me_over', 'debate_topic',
];
const maxPrompts = 3;
const maxPromptAnswer = 150;

/// What someone is looking for (`private.profile_sensitive.looking_for`).
const lookingForKeys = ['serious', 'fun', 'friends', 'unsure'];

/// Heights the server accepts: 3 ft 0 in to 7 ft 11 in.
const minHeightInches = 36;
const maxHeightInches = 95;
const minHeightCm = 91;
const maxHeightCm = 241;

int inchesToCm(int inches) => (inches * 2.54).round();

int cmToInches(int cm) => (cm / 2.54).round().clamp(minHeightInches, maxHeightInches);
