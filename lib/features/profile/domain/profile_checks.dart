import '../../../core/errors/failure.dart';
import 'profile.dart';
import 'profile_answers.dart';

/// The sign-up steps in order: eight about the person, then three about who they want to meet.
enum SetupStep {
  about,
  gender,
  height,
  location,
  photos,
  lifestyle,
  interests,
  prompts,
  meet,
  range,
  goal;

  bool get isLookingFor => index >= meet.index;

  /// This step's place in its part of sign-up, from 1.
  int get number => isLookingFor ? index - meet.index + 1 : index + 1;

  int get total => isLookingFor ? values.length - meet.index : meet.index;
}

/// Least photos needed to finish sign-up.
const minSetupPhotos = 2;

/// Age in whole years on [today].
int ageOn(DateTime birthdate, DateTime today) {
  var age = today.year - birthdate.year;
  if (today.month < birthdate.month || (today.month == birthdate.month && today.day < birthdate.day)) age--;
  return age;
}

/// What still needs fixing on [step], or null when it's done. The server checks everything again.
Failure? checkStep(SetupStep step, ProfileAnswers a, {required DateTime today, required int photos}) => switch (step) {
  SetupStep.about => _checkName(a) ?? _checkBirthday(a.birthdate, today),
  SetupStep.gender =>
    a.genderIdentity.any(GenderKeys.all.contains) ? null : const ValidationFailure(ProfileField.gender),
  SetupStep.height => switch (a.heightCm) {
    final cm? when cm >= minHeightCm && cm <= maxHeightCm => null,
    _ => const ValidationFailure(ProfileField.height),
  },
  SetupStep.location =>
    a.city.trim().isEmpty || a.city.trim().length > 80 ? const ValidationFailure(ProfileField.city) : null,
  SetupStep.photos => photos < minSetupPhotos ? const ValidationFailure(ProfileField.photos) : null,
  SetupStep.lifestyle => null,
  SetupStep.interests => a.interests.length > maxInterests ? const ValidationFailure(ProfileField.interests) : null,
  SetupStep.prompts =>
    a.prompts.isEmpty || a.prompts.length > maxPrompts ? const ValidationFailure(ProfileField.prompts) : null,
  SetupStep.meet => a.interestedIn.isEmpty ? const ValidationFailure(ProfileField.meet) : null,
  SetupStep.range =>
    a.ageMin < 18 || a.ageMax > 99 || a.ageMax < a.ageMin ? const ValidationFailure(ProfileField.ageRange) : null,
  SetupStep.goal => a.lookingFor == null ? const ValidationFailure(ProfileField.lookingFor) : null,
};

/// The first thing to fix before an edit can be saved, or null. Birthday and photos aren't edited here.
Failure? checkEdit(ProfileAnswers a, {required DateTime today}) {
  for (final step in SetupStep.values) {
    final failure = switch (step) {
      SetupStep.about => _checkName(a),
      SetupStep.photos => null,
      _ => checkStep(step, a, today: today, photos: 0),
    };
    if (failure != null) return failure;
  }
  return a.bio.trim().length > 300 ? const ValidationFailure(ProfileField.bio) : null;
}

/// The step that asks about [field], to go back to when the server refuses an answer.
SetupStep? stepFor(ProfileField field) => switch (field) {
  ProfileField.firstName || ProfileField.birthday || ProfileField.under18 => SetupStep.about,
  ProfileField.gender || ProfileField.labels => SetupStep.gender,
  ProfileField.height => SetupStep.height,
  ProfileField.city => SetupStep.location,
  ProfileField.photos => SetupStep.photos,
  ProfileField.interests => SetupStep.interests,
  ProfileField.prompts => SetupStep.prompts,
  ProfileField.meet => SetupStep.meet,
  ProfileField.ageRange => SetupStep.range,
  ProfileField.lookingFor => SetupStep.goal,
  ProfileField.bio => null,
};

Failure? _checkName(ProfileAnswers a) {
  final name = a.firstName.trim();
  return name.isEmpty || name.length > 40 ? const ValidationFailure(ProfileField.firstName) : null;
}

Failure? _checkBirthday(DateTime? birthdate, DateTime today) {
  if (birthdate == null || birthdate.isAfter(today) || birthdate.year < 1900) {
    return const ValidationFailure(ProfileField.birthday);
  }
  return ageOn(birthdate, today) < 18 ? const ValidationFailure(ProfileField.under18) : null;
}
