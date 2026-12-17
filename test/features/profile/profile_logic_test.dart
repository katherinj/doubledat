import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/features/profile/data/profile_repository.dart';
import 'package:double_dat/features/profile/presentation/profile_setup_controller.dart';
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

  group('validateDraft', () {
    Failure? validate({String name = 'Kat', DateTime? birthdate, int min = 21, int max = 30}) => validateDraft(
      firstName: name,
      birthdate: birthdate ?? DateTime(2000, 1, 1),
      ageMin: min,
      ageMax: max,
      today: today,
    );

    test('accepts a valid draft', () => expect(validate(), isNull));

    test('rejects a blank or too-long first name', () {
      expect(
        validate(name: '  '),
        const TypeMatcher<ValidationFailure>().having((f) => f.field, 'field', ProfileField.firstName),
      );
      expect(validate(name: 'x' * 41), isA<ValidationFailure>());
    });

    test('rejects someone under 18', () {
      expect(
        validate(birthdate: DateTime(2008, 12, 14)),
        const TypeMatcher<ValidationFailure>().having((f) => f.field, 'field', ProfileField.under18),
      );
    });

    test('rejects a missing or future birthday', () {
      expect(
        validateDraft(firstName: 'Kat', birthdate: null, ageMin: 21, ageMax: 30, today: today),
        const TypeMatcher<ValidationFailure>().having((f) => f.field, 'field', ProfileField.birthday),
      );
      expect(
        validate(birthdate: DateTime(2027, 1, 1)),
        const TypeMatcher<ValidationFailure>().having((f) => f.field, 'field', ProfileField.birthday),
      );
    });

    test('rejects an age range below 18 or upside down', () {
      expect(validate(min: 17), isA<ValidationFailure>());
      expect(validate(min: 30, max: 25), isA<ValidationFailure>());
    });
  });

  group('validateEdit', () {
    Failure? edit({String name = 'Kat', int min = 24, int max = 32}) =>
        validateEdit(firstName: name, ageMin: min, ageMax: max);

    test('accepts a valid edit', () => expect(edit(), isNull));

    test('rejects a blank or too-long first name', () {
      expect(edit(name: '  '), isA<ValidationFailure>());
      expect(edit(name: 'a' * 41), isA<ValidationFailure>());
    });

    test('rejects an age range below 18 or upside down', () {
      expect(edit(min: 17), isA<ValidationFailure>());
      expect(edit(min: 30, max: 25), isA<ValidationFailure>());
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

    test('maps a refused word to the field it is in', () {
      const cases = {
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
