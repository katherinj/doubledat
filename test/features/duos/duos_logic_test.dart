import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/features/duos/data/duos_repository.dart';
import 'package:double_dat/features/duos/domain/duo.dart';
import 'package:double_dat/features/duos/presentation/join_duo_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('mapDuoException', () {
    Failure map(String code, String message) => mapDuoException(PostgrestException(message: message, code: code));

    test('maps every duo guard message to its problem', () {
      const cases = {
        'you already have 3 duos': DuoProblem.youHaveThreeDuos,
        'your friend already has 3 duos': DuoProblem.friendHasThreeDuos,
        'you have too many open invites': DuoProblem.tooManyOpenInvites,
        'daily invite limit reached': DuoProblem.dailyInviteLimit,
        'invite code is invalid': DuoProblem.inviteInvalid,
        'invite has already been used': DuoProblem.inviteUsed,
        'invite has expired': DuoProblem.inviteExpired,
        "you can't accept your own invite": DuoProblem.ownInvite,
        'you two are already a duo': DuoProblem.alreadyADuo,
        'duo is already set up': DuoProblem.alreadySetUp,
        'duo name must be 40 characters or fewer': DuoProblem.nameTooLong,
        "duo name has a word that isn't allowed": DuoProblem.nameNotAllowed,
        'one of you already has a duo in this color': DuoProblem.colorTaken,
        "that color isn't unlocked yet": DuoProblem.colorLocked,
      };
      for (final MapEntry(key: message, value: problem) in cases.entries) {
        expect(map('22023', message), isA<DuoFailure>().having((f) => f.problem, 'problem', problem), reason: message);
      }
    });

    test('permission errors on a duo are "not found", others mean signed out', () {
      expect(map('42501', 'duo not found'), isA<DuoFailure>().having((f) => f.problem, 'problem', DuoProblem.notFound));
      expect(
        map('42501', 'only the person who sent the invite can set up the duo'),
        isA<DuoFailure>().having((f) => f.problem, 'problem', DuoProblem.onlyInviterCanSetUp),
      );
      expect(map('42501', 'not signed in'), isA<NotSignedInFailure>());
    });

    test('too many code tries is its own problem', () {
      expect(map('54000', 'daily limit reached'), const DuoFailure(DuoProblem.tooManyCodeTries));
    });

    test('anything unexpected is an unknown failure, never raw text', () {
      expect(map('22023', 'some new message'), isA<UnknownFailure>());
      expect(map('XX000', 'internal error'), isA<UnknownFailure>());
    });
  });

  group('invite codes', () {
    test('are normalized from what people type or paste', () {
      expect(normalizeInviteCode(' xo 482-913 '), 'XO482913');
    });

    test('are XO followed by 6 digits', () {
      expect(isValidInviteCode('XO482913'), isTrue);
      expect(isValidInviteCode('XO48291'), isFalse);
      expect(isValidInviteCode('XO4829130'), isFalse);
      expect(isValidInviteCode('XA482913'), isFalse);
      expect(isValidInviteCode('482913'), isFalse);
    });

    test('made before XO codes still pass until they expire', () {
      expect(isValidInviteCode('ABCDEFGHJK'), isTrue);
      expect(isValidInviteCode('ABCDEFGHIO'), isFalse);
    });
  });

  group('MyDuo', () {
    MyDuo duo({required String invitedBy, DuoStatus status = DuoStatus.pending}) => MyDuo(
      myId: 'me',
      duo: Duo(id: 'd', memberA: 'friend', memberB: 'me', invitedBy: invitedBy, status: status),
    );

    test('knows who my friend is whichever column I am in', () {
      expect(duo(invitedBy: 'me').partnerId, 'friend');
    });

    test('a pending duo I invited needs my set-up; one my friend invited does not', () {
      expect(duo(invitedBy: 'me').needsMySetUp, isTrue);
      expect(duo(invitedBy: 'friend').needsMySetUp, isFalse);
      expect(duo(invitedBy: 'me', status: DuoStatus.active).needsMySetUp, isFalse);
    });
  });
}
