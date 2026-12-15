import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/core/router/routes.dart';
import 'package:double_dat/core/telemetry/analytics.dart';
import 'package:double_dat/features/matching/presentation/discover_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_routed.dart';
import 'matching_fixtures.dart';

/// The test screen is short, so scroll a Discover button into view before tapping it.
Future<void> tapAction(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.bySemanticsLabel(label));
  await tester.pumpAndSettle();
  await tester.tap(find.bySemanticsLabel(label));
}

void main() {
  Future<FakeMatchingRepository> pumpDiscover(
    WidgetTester tester, {
    FakeMatchingRepository? matching,
    bool twoDuos = false,
  }) async {
    final fakes = await pumpRouted(
      tester,
      location: Routes.discover,
      duos: FakeDuosRepository(duos: [tacoTwins, if (twoDuos) brunchClub]),
      // Everyone has a photo, so the "hidden from Discover" notice stays out of the way.
      photos: FakePhotosRepository(
        mainPaths: {
          for (final id in [kat.id, tacoTwins.partnerId, 'lou']) id: '$id/a.jpg',
        },
      ),
      matching:
          matching ??
          FakeMatchingRepository(
            cards: {
              tacoTwins.duo.id: [jessAndPriya, rioAndNoor],
            },
          ),
    );
    return fakes.matching;
  }

  testWidgets('the Discover tab sits first in the tab bar', (tester) async {
    await pumpRouted(tester);
    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    expect(find.byType(DiscoverScreen), findsOneWidget);
    expect(find.text('Inbox'), findsOneWidget);
  });

  testWidgets('with no active duo, asks you to make one', (tester) async {
    await pumpRouted(tester, location: Routes.discover);
    expect(find.text('Make a duo to start discovering'), findsOneWidget);
    await tester.tap(find.text('Make a duo'));
    await tester.pumpAndSettle();
    expect(find.text('Invite a friend'), findsOneWidget);
  });

  testWidgets('shows the duo card with names, ages, pronouns, distance and group hangs', (tester) async {
    await pumpDiscover(tester);
    expect(find.text('SWIPING AS'), findsOneWidget);
    expect(find.text('with Maya'), findsOneWidget);
    expect(find.text('Jess & Priya'), findsOneWidget);
    expect(find.text('2 mi'), findsOneWidget);
    expect(find.text('Jess 27 · she/her   Priya 26 · she/they'), findsOneWidget);
    expect(find.text('Karaoke regular'), findsOneWidget);
    expect(find.text('Open to group hangs'), findsOneWidget);
  });

  testWidgets('liking sends the like for my duo, says my friend has 24 hours, and shows the next duo', (tester) async {
    final matching = await pumpDiscover(tester);
    await tapAction(tester, 'Like as a duo');
    await tester.pumpAndSettle();
    expect(matching.liked.single, (from: 'taco', to: 'karaoke'));
    expect(trackedEvents(tester), [AnalyticsEvent.duoLiked]);
    expect(find.text('Liked! Maya has 24 hours to OK it.'), findsOneWidget);
    expect(find.text('Sunday Funday'), findsOneWidget);
  });

  testWidgets('passing hides the duo and shows the next one', (tester) async {
    final matching = await pumpDiscover(tester);
    await tapAction(tester, 'Pass');
    await tester.pumpAndSettle();
    expect(matching.passed.single, (from: 'taco', to: 'karaoke'));
    expect(trackedEvents(tester), [AnalyticsEvent.duoPassed]);
    expect(find.text('Sunday Funday'), findsOneWidget);
  });

  testWidgets('swiping right likes and swiping left passes', (tester) async {
    final matching = await pumpDiscover(tester);
    await tester.drag(find.text('Jess & Priya'), const Offset(400, 0));
    await tester.pumpAndSettle();
    expect(matching.liked.single.to, 'karaoke');
    await tester.drag(find.text('Sunday Funday'), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(matching.passed.single.to, 'sunday');
  });

  testWidgets('a short swipe springs back without deciding', (tester) async {
    final matching = await pumpDiscover(tester);
    await tester.drag(find.text('Jess & Priya'), const Offset(60, 0));
    await tester.pumpAndSettle();
    expect(matching.liked, isEmpty);
    expect(find.text('Jess & Priya'), findsOneWidget);
  });

  testWidgets('when the deck runs out, offers to look again', (tester) async {
    final matching = await pumpDiscover(tester, matching: FakeMatchingRepository());
    expect(find.text('No more duos nearby right now'), findsOneWidget);
    matching.cards[tacoTwins.duo.id] = [rioAndNoor];
    await tester.tap(find.text('Look again'));
    await tester.pumpAndSettle();
    expect(find.text('Sunday Funday'), findsOneWidget);
  });

  testWidgets('the daily limit has its own message', (tester) async {
    await pumpDiscover(
      tester,
      matching: FakeMatchingRepository()..discoverFailure = const MatchingFailure(MatchingProblem.dailyLimit),
    );
    expect(find.text("That's all for today"), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('a network error is friendly and can be retried', (tester) async {
    final matching = await pumpDiscover(
      tester,
      matching: FakeMatchingRepository()..discoverFailure = const NetworkFailure(),
    );
    expect(find.text("We couldn't reach Double Dat. Check your connection and try again."), findsOneWidget);
    matching
      ..discoverFailure = null
      ..cards[tacoTwins.duo.id] = [jessAndPriya];
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Jess & Priya'), findsOneWidget);
  });

  testWidgets('a failed like keeps the card and explains why', (tester) async {
    final matching = await pumpDiscover(tester);
    matching.nextFailure = const MatchingFailure(MatchingProblem.duoNotActive);
    await tapAction(tester, 'Like as a duo');
    await tester.pumpAndSettle();
    expect(find.text("This duo is paused, so it can't see or like other duos right now."), findsOneWidget);
    expect(find.text('Jess & Priya'), findsOneWidget);
    expect(trackedEvents(tester), isEmpty);
  });

  testWidgets('switching duos shows the other duo’s deck', (tester) async {
    await pumpDiscover(
      tester,
      twoDuos: true,
      matching: FakeMatchingRepository(
        cards: {
          tacoTwins.duo.id: [jessAndPriya],
          brunchClub.duo.id: [rioAndNoor],
        },
      ),
    );
    expect(find.text('Jess & Priya'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Swipe as your duo with Lou'));
    await tester.pumpAndSettle();
    expect(find.text('Sunday Funday'), findsOneWidget);
  });

  testWidgets('the card fits at 200% text size', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpDiscover(tester, twoDuos: true);
    expect(tester.takeException(), isNull);
    expect(find.text('Jess & Priya'), findsOneWidget);
  });
}
