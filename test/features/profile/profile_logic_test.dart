import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/features/location/data/city_lookup.dart';
import 'package:double_dat/features/profile/data/profile_repository.dart';
import 'package:double_dat/features/profile/domain/profile.dart';
import 'package:double_dat/features/profile/domain/profile_answers.dart';
import 'package:double_dat/features/profile/domain/profile_checks.dart';
import 'package:double_dat/features/profile/presentation/widgets/questions/about_question.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  final today = DateTime(2026, 12, 13);

  group('ageOn', () {
    test('counts a birthday that already happened this year', () {
      expect(ageOn(DateTime(2000, 1, 1), today), 26);
    });
    test('does not count a birthday later this year', () {
      expect(ageOn(DateTime(2000, 12, 14), today), 25);
    });
    test('turns 18 on the 18th birthday', () {
      expect(ageOn(DateTime(2008, 12, 13), today), 18);
      expect(ageOn(DateTime(2008, 12, 14), today), 17);
    });
  });

  /// Every answer filled in.
  final done = ProfileAnswers(
    firstName: 'Kat',
    birthdate: DateTime(2000, 1, 1),
    genderIdentity: const [GenderKeys.woman, 'genderfluid'],
    heightCm: 168,
    city: 'Austin, TX',
    prompts: const [PromptAnswer(prompt: 'best_story', answer: 'got lost in Lisbon')],
    interestedIn: const [GenderKeys.man],
    lookingFor: 'fun',
  );

  group('checkStep', () {
    ProfileField? field(SetupStep step, ProfileAnswers answers, {int photos = 2}) =>
        switch (checkStep(step, answers, today: today, photos: photos)) {
          ValidationFailure(:final field) => field,
          _ => null,
        };

    test('a finished set of answers passes every step', () {
      for (final step in SetupStep.values) {
        expect(field(step, done), isNull, reason: step.name);
      }
    });

    test('each step says what is missing or wrong', () {
      final cases = <(SetupStep, ProfileAnswers, ProfileField)>[
        (SetupStep.about, done.copyWith(firstName: '  '), ProfileField.firstName),
        (SetupStep.about, done.copyWith(firstName: 'x' * 41), ProfileField.firstName),
        (SetupStep.about, done.copyWith(birthdate: null), ProfileField.birthday),
        (SetupStep.about, done.copyWith(birthdate: DateTime(2027)), ProfileField.birthday),
        (SetupStep.about, done.copyWith(birthdate: DateTime(2008, 12, 14)), ProfileField.under18),
        (SetupStep.gender, done.copyWith(genderIdentity: []), ProfileField.gender),
        (SetupStep.gender, done.copyWith(genderIdentity: ['genderfluid']), ProfileField.gender),
        (SetupStep.height, done.copyWith(heightCm: null), ProfileField.height),
        (SetupStep.height, done.copyWith(heightCm: 90), ProfileField.height),
        (SetupStep.location, done.copyWith(city: ' '), ProfileField.city),
        (SetupStep.interests, done.copyWith(interests: interestKeys.sublist(0, 6)), ProfileField.interests),
        (SetupStep.prompts, done.copyWith(prompts: []), ProfileField.prompts),
        (SetupStep.meet, done.copyWith(interestedIn: []), ProfileField.meet),
        (SetupStep.range, done.copyWith(ageMin: 17), ProfileField.ageRange),
        (SetupStep.range, done.copyWith(ageMin: 40, ageMax: 30), ProfileField.ageRange),
        (SetupStep.goal, done.copyWith(lookingFor: null), ProfileField.lookingFor),
      ];
      for (final (step, answers, expected) in cases) {
        expect(field(step, answers), expected, reason: '${step.name}: ${expected.name}');
        expect(stepFor(expected), step);
      }
      expect(field(SetupStep.photos, done, photos: 1), ProfileField.photos);
    });
  });

  group('checkEdit', () {
    test('accepts finished answers without a birthday, which cannot be edited', () {
      expect(checkEdit(done.copyWith(birthdate: null), today: today), isNull);
    });

    test('rejects a blank name and a bio over 300 characters', () {
      expect(checkEdit(done.copyWith(firstName: ' '), today: today), isA<ValidationFailure>());
      expect(checkEdit(done.copyWith(bio: 'x' * 301), today: today), isA<ValidationFailure>());
    });
  });

  test('a birthday needs three parts that make a real date', () {
    expect(birthdayFrom(month: '2', day: '29', year: '2000'), DateTime(2000, 2, 29));
    expect(birthdayFrom(month: '02', day: '30', year: '2000'), isNull);
    expect(birthdayFrom(month: '13', day: '1', year: '2000'), isNull);
    expect(birthdayFrom(month: '1', day: '1', year: '99'), isNull);
    expect(birthdayFrom(month: '', day: '1', year: '2000'), isNull);
  });

  test('every height on the feet wheels survives the trip through centimeters', () {
    for (var inches = minHeightInches; inches <= maxHeightInches; inches++) {
      final cm = inchesToCm(inches);
      expect(cm, inInclusiveRange(minHeightCm, maxHeightCm));
      expect(cmToInches(cm), inches);
    }
  });

  test('a city name leaves out empty and repeated parts', () {
    expect(cityName(locality: 'Austin', region: 'TX'), 'Austin, TX');
    expect(cityName(locality: '', county: 'Travis County', region: 'TX'), 'Travis County, TX');
    expect(cityName(locality: 'Singapore', region: 'Singapore'), 'Singapore');
    expect(cityName(region: 'TX'), isNull);
  });

  group('answerParams', () {
    test('sends trimmed text and a location rounded to about 100 m', () {
      final params = answerParams(
        done.copyWith(firstName: ' Kat ', coordinates: (latitude: 30.267153, longitude: -97.743957)),
      );
      expect(params['p_first_name'], 'Kat');
      expect((params['p_latitude'], params['p_longitude']), (30.267, -97.744));
      expect(params['p_prompts'], [
        {'prompt': 'best_story', 'answer': 'got lost in Lisbon'},
      ]);
    });

    test('skipped lifestyle questions are sent as empty', () {
      final params = answerParams(done.copyWith(lifestyle: {LifestyleTopic.kids: 'want'}));
      expect((params['p_kids'], params['p_drinking']), ('want', null));
      expect(params, contains('p_drinking'));
    });
  });

  group('mapProfileException', () {
    test('maps each server guard to its field', () {
      expect(
        mapProfileException(const PostgrestException(message: 'you must be 18 or older', code: '22023')),
        const TypeMatcher<ValidationFailure>().having((f) => f.field, 'field', ProfileField.under18),
      );
      expect(
        mapProfileException(const PostgrestException(message: 'age range must be within 18 to 99', code: '22023')),
        const TypeMatcher<ValidationFailure>().having((f) => f.field, 'field', ProfileField.ageRange),
      );
    });

    test('maps each sign-up answer the server refuses to its question', () {
      const cases = {
        'city must be 1 to 80 characters': ProfileField.city,
        'height must be 91 to 241 cm': ProfileField.height,
        'choose how you identify': ProfileField.gender,
        'choose who you want to meet': ProfileField.meet,
        'choose what you are looking for': ProfileField.lookingFor,
        'pick up to 5 different interests': ProfileField.interests,
        'answer 1 to 3 different prompts in up to 150 characters': ProfileField.prompts,
      };
      for (final MapEntry(key: message, value: field) in cases.entries) {
        expect(
          mapProfileException(PostgrestException(message: message, code: '22023')),
          isA<ValidationFailure>().having((f) => f.field, 'field', field),
          reason: message,
        );
      }
    });

    test('moving again within 15 minutes maps to the location message, not the daily limit', () {
      expect(
        mapProfileException(const PostgrestException(message: 'location changed too recently', code: '54000')),
        isA<LocationFailure>().having((f) => f.problem, 'problem', LocationProblem.tooSoon),
      );
    });

    test('maps a refused word to the field it is in', () {
      const cases = {
        "a prompt answer has a word that isn't allowed": ProfileField.prompts,
        "city has a word that isn't allowed": ProfileField.city,
        "first name has a word that isn't allowed": ProfileField.firstName,
        "bio has a word that isn't allowed": ProfileField.bio,
        "a label has a word that isn't allowed": ProfileField.labels,
      };
      for (final MapEntry(key: message, value: field) in cases.entries) {
        expect(
          mapProfileException(PostgrestException(message: message, code: '22023')),
          isA<ValidationFailure>()
              .having((f) => f.field, 'field', field)
              .having((f) => f.wordNotAllowed, 'wordNotAllowed', true),
          reason: message,
        );
      }
    });

    test('maps the edit guards: bio length, a changed birthday, and the daily limit', () {
      expect(
        mapProfileException(const PostgrestException(message: 'bio must be 300 characters or fewer', code: '22023')),
        const TypeMatcher<ValidationFailure>().having((f) => f.field, 'field', ProfileField.bio),
      );
      expect(
        mapProfileException(const PostgrestException(message: 'birthdate cannot be changed', code: '22023')),
        const TypeMatcher<ValidationFailure>().having((f) => f.field, 'field', ProfileField.birthday),
      );
      expect(
        mapProfileException(const PostgrestException(message: 'daily limit reached', code: '54000')),
        isA<TooManyRequestsFailure>(),
      );
    });

    test('a profile refused for lack of a device check maps to DeviceNotVerifiedFailure', () {
      expect(
        mapProfileException(const PostgrestException(message: 'device not verified', code: '42501')),
        isA<DeviceNotVerifiedFailure>(),
      );
    });

    test('a permission error means the person is not signed in', () {
      expect(
        mapProfileException(const PostgrestException(message: 'not signed in', code: '42501')),
        isA<NotSignedInFailure>(),
      );
    });

    test('anything else is unknown, so raw database text never reaches the screen', () {
      expect(
        mapProfileException(const PostgrestException(message: 'relation does not exist', code: '42P01')),
        isA<UnknownFailure>(),
      );
      expect(mapProfileException(const PostgrestException(message: 'new guard', code: '22023')), isA<UnknownFailure>());
    });
  });
}
