import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/features/auth/data/auth_repository.dart';
import 'package:double_dat/features/location/data/discovery_settings_repository.dart';
import 'package:double_dat/features/matching/data/matching_repository.dart';
import 'package:double_dat/features/matching/domain/matching.dart';
import 'package:double_dat/features/matching/presentation/discover_controller.dart';
import 'package:double_dat/features/matching/presentation/duo_names.dart';
import 'package:double_dat/l10n/app_localizations_en.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../helpers/fakes.dart';

PostgrestException _pg(String code, String message) => PostgrestException(message: message, code: code);

DiscoverDuo _card(String id) => DiscoverDuo(duoId: id, color: 'blue');

void main() {
  group('mapMatchingException', () {
    test('the daily limit maps to dailyLimit whatever the message', () {
      expect(mapMatchingException(_pg('54000', 'daily limit reached')), isA<MatchingFailure>());
      expect((mapMatchingException(_pg('54000', 'anything')) as MatchingFailure).problem, MatchingProblem.dailyLimit);
    });

    test('each guard message maps to its problem', () {
      final cases = {
        ('42501', 'duo not found'): MatchingProblem.duoNotFound,
        ('42501', 'like not found'): MatchingProblem.likeNotFound,
        ('42501', 'only your friend can decide on this like'): MatchingProblem.notYourDecision,
        ('22023', "this duo isn't active"): MatchingProblem.duoNotActive,
        ('22023', 'your duo already liked this duo'): MatchingProblem.alreadyLiked,
        ('22023', 'you already matched with this duo'): MatchingProblem.alreadyMatched,
        ('22023', 'the veto window has closed'): MatchingProblem.vetoWindowClosed,
      };
      for (final MapEntry(key: (code, message), value: problem) in cases.entries) {
        expect((mapMatchingException(_pg(code, message)) as MatchingFailure).problem, problem, reason: message);
      }
    });

    test('other permission errors mean signed out, anything else is unknown', () {
      expect(mapMatchingException(_pg('42501', 'complete your profile first')), isA<NotSignedInFailure>());
      expect(mapMatchingException(_pg('XX000', 'boom')), isA<UnknownFailure>());
    });
  });

  group('rows from the database', () {
    test('a discover_duos row becomes a card without ids or private fields', () {
      final card = DiscoverDuo.fromJson({
        'duo_id': 'd1',
        'duo_name': null,
        'color': 'blue',
        'group_hang_ok': true,
        'distance_miles': 2,
        'members': [
          {
            'id': 'p1',
            'first_name': 'Jess',
            'age': 27,
            'pronouns': ['she/her'],
            'bio': 'Karaoke',
            'city': 'Austin',
            'photo': 'p1/a.jpg',
          },
        ],
      });
      expect(
        card.members.single,
        const DuoMember(
          firstName: 'Jess',
          photo: 'p1/a.jpg',
          age: 27,
          pronouns: ['she/her'],
          bio: 'Karaoke',
          city: 'Austin',
        ),
      );
      expect(card.groupHangOk, isTrue);
      expect(card.distanceMiles, 2);
    });

    test('a my_likes row becomes a like', () {
      final like = DuoLike.fromJson({
        'like_id': 'l1',
        'from_duo': 'mine',
        'liked_by': 'friend',
        'status': 'pending_veto',
        'veto_deadline': '2026-12-14T12:00:00Z',
        'created_at': '2026-12-13T12:00:00Z',
        'to_duo': 'theirs',
        'to_duo_name': null,
        'to_duo_color': 'blue',
        'to_duo_members': [
          {
            'first_name': 'Jess',
            'age': 27,
            'pronouns': ['she/her'],
          },
        ],
      });
      expect(like.status, LikeStatus.pendingVeto);
      expect(like.toDuoMembers.single.firstName, 'Jess');
    });
  });

  group('the veto window', () {
    final deadline = DateTime.utc(2026, 12, 14, 12);
    DuoLike like({String likedBy = 'friend', LikeStatus status = LikeStatus.pendingVeto}) => DuoLike(
      likeId: 'l1',
      fromDuo: 'mine',
      likedBy: likedBy,
      status: status,
      vetoDeadline: deadline,
      createdAt: deadline.subtract(const Duration(hours: 24)),
      toDuo: 'theirs',
      toDuoColor: 'blue',
    );

    test("partner can veto within 24 hours of their friend's like", () {
      expect(like().waitsForMe('me', deadline.subtract(const Duration(hours: 23))), isTrue);
    });

    test('the person who liked never decides on their own like', () {
      expect(like(likedBy: 'me').waitsForMe('me', deadline.subtract(const Duration(hours: 1))), isFalse);
    });

    test('nothing waits once the window has closed or the like is active', () {
      expect(like().waitsForMe('me', deadline.add(const Duration(minutes: 1))), isFalse);
      expect(like(status: LikeStatus.active).waitsForMe('me', deadline.subtract(const Duration(hours: 1))), isFalse);
    });

    test('hours left round up and never show 0 while the window is open', () {
      expect(like().hoursLeft(deadline.subtract(const Duration(hours: 22, minutes: 30))), 23);
      expect(like().hoursLeft(deadline.subtract(const Duration(minutes: 5))), 1);
      expect(like().hoursLeft(deadline.add(const Duration(minutes: 5))), 0);
    });
  });

  group('duo names', () {
    final l10n = AppLocalizationsEn();

    test('a named duo uses its name, an unnamed one its members', () {
      expect(duoDisplayName(l10n, 'Karaoke Queens', ['Jess', 'Priya']), 'Karaoke Queens');
      expect(duoDisplayName(l10n, null, ['Jess', 'Priya']), 'Jess & Priya');
      expect(duoDisplayName(l10n, '  ', ['Jess']), 'Jess');
    });
  });

  group('DiscoverDeck', () {
    ProviderContainer container(FakeMatchingRepository fake) {
      final c = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          matchingRepositoryProvider.overrideWith((ref) => fake),
          authRepositoryProvider.overrideWith((ref) => FakeAuthRepository(signedInAs: 'u1')),
          discoverySettingsRepositoryProvider.overrideWith((ref) => FakeDiscoverySettingsRepository()),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('a liked card leaves the deck and the like is sent for my duo', () async {
      final fake = FakeMatchingRepository(
        cards: {
          'mine': [_card('a'), _card('b')],
        },
      );
      final c = container(fake);
      final sub = c.listen(discoverDeckProvider('mine'), (_, _) {});
      addTearDown(sub.close);
      await c.read(discoverDeckProvider('mine').future);

      expect(await c.read(discoverDeckProvider('mine').notifier).like(_card('a')), isNull);
      expect(fake.liked.single, (from: 'mine', to: 'a'));
      expect(c.read(discoverDeckProvider('mine')).value?.map((d) => d.duoId), ['b']);
    });

    test('a failed pass keeps the card and returns the failure', () async {
      final fake = FakeMatchingRepository(
        cards: {
          'mine': [_card('a')],
        },
      )..nextFailure = const NetworkFailure();
      final c = container(fake);
      final sub = c.listen(discoverDeckProvider('mine'), (_, _) {});
      addTearDown(sub.close);
      await c.read(discoverDeckProvider('mine').future);

      expect(await c.read(discoverDeckProvider('mine').notifier).pass(_card('a')), isA<NetworkFailure>());
      expect(c.read(discoverDeckProvider('mine')).value?.length, 1);
    });

    test('a card my friend already liked leaves the deck with a friendly failure', () async {
      final fake = FakeMatchingRepository(
        cards: {
          'mine': [_card('a')],
        },
      )..nextFailure = const MatchingFailure(MatchingProblem.alreadyLiked);
      final c = container(fake);
      final sub = c.listen(discoverDeckProvider('mine'), (_, _) {});
      addTearDown(sub.close);
      await c.read(discoverDeckProvider('mine').future);

      final failure = await c.read(discoverDeckProvider('mine').notifier).like(_card('a'));
      expect((failure as MatchingFailure?)?.problem, MatchingProblem.alreadyLiked);
      expect(c.read(discoverDeckProvider('mine')).value, isEmpty);
    });
  });
}
