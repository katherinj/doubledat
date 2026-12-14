import 'dart:math' as math;

import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/core/router/routes.dart';
import 'package:double_dat/core/theme/dd_colors.dart';
import 'package:double_dat/features/chat/presentation/chat_screen.dart';
import 'package:double_dat/features/duos/presentation/widgets/avatar_pair.dart';
import 'package:double_dat/features/matching/domain/matching.dart';
import 'package:double_dat/features/matching/presentation/discover_screen.dart';
import 'package:double_dat/features/matching/presentation/widgets/match_cards.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_routed.dart';
import 'matching_fixtures.dart';

Future<FakeMatchingRepository> pumpInbox(WidgetTester tester, FakeMatchingRepository matching) async {
  final fakes = await pumpRouted(
    tester,
    location: Routes.inbox,
    duos: FakeDuosRepository(duos: [tacoTwins]),
    matching: matching,
  );
  return fakes.matching;
}

Future<void> tapVisible(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  group('Inbox', () {
    testWidgets('with nothing waiting, explains what will show up', (tester) async {
      await pumpInbox(tester, FakeMatchingRepository());
      expect(find.text('Nothing waiting'), findsOneWidget);
    });

    testWidgets("my friend's like waits for my OK with the time left", (tester) async {
      await pumpInbox(tester, FakeMatchingRepository(likes: [likeOfJessAndPriya()]));
      expect(find.text('NEEDS YOUR OK'), findsOneWidget);
      expect(find.text('Kat & Maya'), findsOneWidget);
      expect(find.text('23h left'), findsOneWidget);
      expect(find.textContaining('Maya liked Jess & Priya.'), findsOneWidget);
      expect(find.textContaining('It goes through unless you veto.'), findsOneWidget);
    });

    testWidgets("the liked duo's avatars show their color on the white veto card", (tester) async {
      await pumpInbox(tester, FakeMatchingRepository(likes: [likeOfJessAndPriya()]));
      final fills = tester
          .widgetList<DecoratedBox>(find.descendant(of: find.byType(AvatarPair), matching: find.byType(DecoratedBox)))
          .map((box) => (box.decoration as BoxDecoration).color);
      final blue = DdAppColors.byKey('blue');
      expect(fills, [blue.color, blue.tint]);
    });

    testWidgets('partner can veto within 24 hours, and the like disappears', (tester) async {
      final matching = await pumpInbox(tester, FakeMatchingRepository(likes: [likeOfJessAndPriya()]));
      await tapVisible(tester, 'Veto');
      expect(matching.vetoed, ['like-1']);
      expect(find.text('Vetoed. Only you two will ever know.'), findsOneWidget);
      expect(find.text('NEEDS YOUR OK'), findsNothing);
    });

    testWidgets("saying I'm in without a like back says it's waiting on them", (tester) async {
      final matching = await pumpInbox(tester, FakeMatchingRepository(likes: [likeOfJessAndPriya()]));
      await tapVisible(tester, "I'm in");
      expect(matching.approved, ['like-1']);
      expect(find.text("You're in! If they like you back, it's a double."), findsOneWidget);
    });

    testWidgets("saying I'm in when they already liked back opens It's a double!", (tester) async {
      await pumpInbox(tester, FakeMatchingRepository(likes: [likeOfJessAndPriya()])..matchOnApprove = tacoMatch());
      await tapVisible(tester, "I'm in");
      expect(find.text("It's a double!"), findsOneWidget);
      expect(find.text('Cotton candy'), findsOneWidget);
    });

    testWidgets('a refused decision is explained, not shown raw', (tester) async {
      await pumpInbox(
        tester,
        FakeMatchingRepository(likes: [likeOfJessAndPriya()])
          ..nextFailure = const MatchingFailure(MatchingProblem.vetoWindowClosed),
      );
      await tapVisible(tester, 'Veto');
      expect(find.text('The 24 hours are up, so this one is already decided.'), findsOneWidget);
    });

    testWidgets('my own like waits on my friend; an approved one waits on them', (tester) async {
      await pumpInbox(
        tester,
        FakeMatchingRepository(
          likes: [
            likeOfJessAndPriya(likedBy: kat.id, left: const Duration(hours: 17, minutes: 30)),
            likeOfJessAndPriya(id: 'like-2', status: LikeStatus.active, left: const Duration(hours: -2)),
          ],
        ),
      );
      expect(find.text('WAITING ON YOUR FRIEND'), findsOneWidget);
      expect(find.text('You liked Jess & Priya as Kat & Maya. Maya has 18h to veto.'), findsOneWidget);
      expect(find.text('WAITING ON THEM'), findsOneWidget);
      expect(find.text('Jess & Priya, liked as Kat & Maya'), findsOneWidget);
      expect(find.text('Veto'), findsNothing);
    });

    testWidgets('a match row opens its group chat', (tester) async {
      await pumpInbox(tester, FakeMatchingRepository(matches: [tacoMatch()]));
      expect(find.text('MATCHES'), findsOneWidget);
      expect(find.text("It's a double with Kat & Maya"), findsOneWidget);
      await tapVisible(tester, 'Jess & Priya');
      expect(find.byType(ChatScreen), findsOneWidget);
    });

    testWidgets('a network error is friendly and can be retried', (tester) async {
      final matching = await pumpInbox(tester, FakeMatchingRepository()..fetchFailure = const NetworkFailure());
      expect(find.text("We couldn't reach Double Dat. Check your connection and try again."), findsOneWidget);
      matching
        ..fetchFailure = null
        ..likes.add(likeOfJessAndPriya());
      await tapVisible(tester, 'Try again');
      expect(find.text('NEEDS YOUR OK'), findsOneWidget);
    });

    testWidgets('the veto card fits at 200% text size', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpInbox(
        tester,
        FakeMatchingRepository(
          likes: [
            likeOfJessAndPriya(),
            likeOfJessAndPriya(id: 'like-2', likedBy: kat.id),
          ],
          matches: [tacoMatch()],
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group("It's a double!", () {
    Future<void> pumpMatch(WidgetTester tester, DuoMatch match) => pumpRouted(
      tester,
      location: Routes.matchFor(match.id),
      matching: FakeMatchingRepository(matches: [match]),
    );

    testWidgets('celebrates both duos and the color they mixed', (tester) async {
      await pumpMatch(tester, tacoMatch());
      expect(find.text("It's a double!"), findsOneWidget);
      expect(find.text('All four of you said yes.'), findsOneWidget);
      expect(find.bySemanticsLabel('Kat & Maya matched with Jess & Priya'), findsOneWidget);
      expect(find.text('YOUR DUO COLORS JUST MIXED'), findsOneWidget);
      expect(find.text('Cotton candy'), findsOneWidget);
      expect(find.text('New color unlocked'), findsOneWidget);
    });

    testWidgets('a mix I already had shows its name only', (tester) async {
      await pumpMatch(tester, tacoMatch(unlockedMixForMe: false));
      expect(find.text('Cotton candy'), findsOneWidget);
      expect(find.text('New color unlocked'), findsNothing);
    });

    testWidgets('two duos with the same color make no mix', (tester) async {
      await pumpMatch(tester, tacoMatch(theirColor: 'pink', unlockedMixForMe: false));
      expect(find.text('YOU BOTH PICKED THIS COLOR'), findsOneWidget);
      expect(find.text('Pink'), findsOneWidget);
      expect(find.text('New color unlocked'), findsNothing);
    });

    testWidgets('the main button opens the group chat', (tester) async {
      await pumpMatch(tester, tacoMatch());
      await tapVisible(tester, 'Open your group chat');
      expect(find.byType(ChatScreen), findsOneWidget);
    });

    testWidgets('keep swiping goes back to Discover', (tester) async {
      await pumpMatch(tester, tacoMatch());
      await tapVisible(tester, 'Keep swiping');
      expect(find.byType(DiscoverScreen), findsOneWidget);
    });

    testWidgets('a match that is gone says so', (tester) async {
      await pumpRouted(tester, location: Routes.matchFor('nope'));
      expect(find.text("This match isn't available anymore."), findsOneWidget);
    });

    testWidgets('with Reduce Motion the cards are in place at once', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await pumpRouted(
        tester,
        location: Routes.matchFor('match-1'),
        matching: FakeMatchingRepository(matches: [tacoMatch()]),
        settle: false,
      );
      // The first frame that shows the cards already has the heart at full size: nothing pops in.
      for (var i = 0; i < 60 && find.byType(MatchCards).evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      final cards = find.byType(MatchCards);
      // x scale of each transform (tilts keep 1; the heart would start at 0 if it popped in).
      final scales = tester
          .widgetList<Transform>(find.descendant(of: cards, matching: find.byType(Transform)))
          .map((t) => math.sqrt(math.pow(t.transform.entry(0, 0), 2) + math.pow(t.transform.entry(1, 0), 2)));
      expect(scales, hasLength(3));
      expect(scales, everyElement(closeTo(1, 0.001)));
      // The cards are already in place, not sliding in from the sides.
      final lefts = tester
          .widgetList<Positioned>(find.descendant(of: cards, matching: find.byType(Positioned)))
          .map((p) => p.left ?? p.right);
      expect(lefts, containsAll([8.0]));
      expect(lefts.every((x) => x != null && x >= 0), isTrue);
      expect(find.bySemanticsLabel('Kat & Maya matched with Jess & Priya'), findsOneWidget);
    });

    testWidgets('fits at 200% text size', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpMatch(tester, tacoMatch());
      expect(tester.takeException(), isNull);
    });
  });
}
