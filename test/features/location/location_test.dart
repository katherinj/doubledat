import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/core/router/routes.dart';
import 'package:double_dat/features/location/data/device_location.dart';
import 'package:double_dat/features/location/data/discovery_settings_repository.dart';
import 'package:double_dat/features/location/data/location_sharing.dart';
import 'package:double_dat/features/location/domain/discovery_settings.dart';
import 'package:double_dat/features/matching/data/matching_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../../helpers/fakes.dart';
import '../../helpers/pump_routed.dart';
import '../matching/matching_fixtures.dart';

void main() {
  const noLocation = DiscoverySettings();

  group('location logic', () {
    test('coordinates are rounded to about 100 m before they leave the phone', () {
      expect(roundCoordinate(30.267153), 30.267);
      expect(roundCoordinate(-97.743957), -97.744);
    });

    test('settings are read from the server row', () {
      expect(
        DiscoverySettings.fromJson({'has_location': true, 'max_distance_miles': 50}),
        const DiscoverySettings(hasLocation: true, maxDistanceMiles: 50),
      );
    });

    test('a missing location is its own matching problem', () {
      final failure = mapMatchingException(const PostgrestException(message: 'location needed', code: '22023'));
      expect(failure, isA<MatchingFailure>().having((f) => f.problem, 'problem', MatchingProblem.locationNeeded));
    });

    test('refreshing never asks for permission', () async {
      final device = FakeDeviceLocation(state: LocationAccess.askable);
      final settings = FakeDiscoverySettingsRepository();
      await LocationSharing(device, settings).refresh();
      expect(device.asked, 0);
      expect(settings.updates, isEmpty);
    });

    test('Discover refreshes the location only the first time it opens', () async {
      final settings = FakeDiscoverySettingsRepository();
      final sharing = LocationSharing(FakeDeviceLocation(), settings);
      await sharing.refreshOnOpen();
      await sharing.refreshOnOpen();
      expect(settings.updates, hasLength(1));
    });
  });

  Future<({FakeDiscoverySettingsRepository discovery, FakeDeviceLocation device, FakeMatchingRepository matching})>
  pump(
    WidgetTester tester, {
    String location = Routes.discover,
    DiscoverySettings settings = noLocation,
    FakeDeviceLocation? device,
    bool cards = true,
  }) async {
    final discovery = FakeDiscoverySettingsRepository(settings: settings);
    final phone = device ?? FakeDeviceLocation(state: LocationAccess.askable);
    final matching = FakeMatchingRepository(
      cards: {
        tacoTwins.duo.id: [if (cards) jessAndPriya],
      },
    );
    await pumpRouted(
      tester,
      location: location,
      duos: FakeDuosRepository(duos: [tacoTwins]),
      photos: FakePhotosRepository(
        mainPaths: {
          for (final id in [kat.id, tacoTwins.partnerId]) id: '$id/a.jpg',
        },
      ),
      matching: matching,
      discovery: discovery,
      device: phone,
    );
    return (discovery: discovery, device: phone, matching: matching);
  }

  /// Me is a long lazy list, so its Discover rows exist only once scrolled to.
  Future<void> scrollToDistance(WidgetTester tester) =>
      tester.scrollUntilVisible(find.text('Distance'), 200, scrollable: find.byType(Scrollable).first);

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  void resume(WidgetTester tester) {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
  }

  group('Discover', () {
    testWidgets('explains why it needs a location before the system asks', (tester) async {
      final fakes = await pump(tester);
      expect(find.text('See duos near you'), findsOneWidget);
      expect(find.text('Jess & Priya'), findsNothing);
      expect(fakes.device.asked, 0);
    });

    testWidgets('sharing a location shows duos', (tester) async {
      final fakes = await pump(tester);
      await tapText(tester, 'Share my location');
      expect(fakes.device.asked, 1);
      expect(fakes.discovery.updates, hasLength(1));
      expect(find.text('Jess & Priya'), findsOneWidget);
    });

    testWidgets('saying no once keeps the explanation', (tester) async {
      final fakes = await pump(
        tester,
        device: FakeDeviceLocation(state: LocationAccess.askable, answer: LocationAccess.askable),
      );
      await tapText(tester, 'Share my location');
      expect(find.text('See duos near you'), findsOneWidget);
      expect(fakes.discovery.updates, isEmpty);
    });

    testWidgets('saying no for good points to the settings, and coming back checks again', (tester) async {
      final fakes = await pump(
        tester,
        device: FakeDeviceLocation(state: LocationAccess.askable, answer: LocationAccess.blocked),
      );
      await tapText(tester, 'Share my location');
      expect(find.text('Location is off for Double Dat'), findsOneWidget);

      await tapText(tester, 'Open settings');
      expect(fakes.device.openedSettings, [LocationAccess.blocked]);
      fakes.device.state = LocationAccess.allowed;
      resume(tester);
      await tester.pumpAndSettle();
      await tapText(tester, 'Share my location');
      expect(find.text('Jess & Priya'), findsOneWidget);
    });

    testWidgets('location off for the whole phone has its own message', (tester) async {
      final fakes = await pump(tester, device: FakeDeviceLocation(state: LocationAccess.servicesOff));
      expect(find.text('Location is off on your phone'), findsOneWidget);
      fakes.device.state = LocationAccess.allowed;
      await tapText(tester, 'Try again');
      expect(find.text('Jess & Priya'), findsOneWidget);
    });

    testWidgets('a location that can’t be found is explained and can be retried', (tester) async {
      final device = FakeDeviceLocation()..readFailure = const LocationFailure(LocationProblem.unavailable);
      await pump(tester, device: device);
      await tapText(tester, 'Share my location');
      expect(find.text("We couldn't find your location. Try again in a moment."), findsOneWidget);
      device.readFailure = null;
      await tapText(tester, 'Share my location');
      expect(find.text('Jess & Priya'), findsOneWidget);
    });

    testWidgets('sharing again too soon says how long to wait', (tester) async {
      final fakes = await pump(tester);
      fakes.discovery.tooSoon = true;
      await tapText(tester, 'Share my location');
      expect(find.text('Your location changed a moment ago. Try again in about 15 minutes.'), findsOneWidget);
      expect(find.text('See duos near you'), findsOneWidget);
    });

    testWidgets('a shared location keeps working when the phone can’t be read', (tester) async {
      await pump(
        tester,
        settings: const DiscoverySettings(hasLocation: true),
        device: FakeDeviceLocation()..readFailure = const LocationFailure(LocationProblem.unavailable),
      );
      expect(find.text('Jess & Priya'), findsOneWidget);
    });

    testWidgets('coming back to the app updates the location and keeps the card', (tester) async {
      final fakes = await pump(
        tester,
        settings: const DiscoverySettings(hasLocation: true),
        device: FakeDeviceLocation(),
      );
      expect(fakes.discovery.updates, hasLength(1));
      resume(tester);
      await tester.pumpAndSettle();
      expect(fakes.discovery.updates, hasLength(2));
      expect(find.text('Jess & Priya'), findsOneWidget);
    });

    testWidgets('settings that don’t load show a friendly error with a retry', (tester) async {
      final discovery = FakeDiscoverySettingsRepository()..fetchFailure = const NetworkFailure();
      await pumpRouted(
        tester,
        location: Routes.discover,
        duos: FakeDuosRepository(duos: [tacoTwins]),
        discovery: discovery,
      );
      expect(find.text("We couldn't reach Double Dat. Check your connection and try again."), findsOneWidget);
      discovery.fetchFailure = null;
      await tapText(tester, 'Try again');
      expect(find.text('No more duos nearby right now'), findsOneWidget);
    });

    testWidgets('a location deleted on another phone leads back to sharing it', (tester) async {
      final fakes = await pump(tester, settings: const DiscoverySettings(hasLocation: true), cards: false);
      fakes.matching.discoverFailure = const MatchingFailure(MatchingProblem.locationNeeded);
      await tapText(tester, 'Look again');
      expect(find.text('Share your location to see duos nearby.'), findsOneWidget);
      fakes.discovery.settings = noLocation;
      await tapText(tester, 'Try again');
      expect(find.text('See duos near you'), findsOneWidget);
    });

    testWidgets('with nobody nearby, widening the distance reloads the deck', (tester) async {
      final fakes = await pump(tester, settings: const DiscoverySettings(hasLocation: true), cards: false);
      expect(find.text('Try widening your distance, or check back soon.'), findsOneWidget);
      await tapText(tester, 'Change distance');
      fakes.matching.cards[tacoTwins.duo.id] = [jessAndPriya];
      await tapText(tester, 'Up to 50 miles');
      expect(fakes.discovery.settings.maxDistanceMiles, 50);
      expect(find.text('Jess & Priya'), findsOneWidget);
    });

    testWidgets('at the longest distance, it doesn’t suggest widening', (tester) async {
      await pump(tester, settings: const DiscoverySettings(hasLocation: true, maxDistanceMiles: 100), cards: false);
      expect(find.text('New duos join every day. Check back soon.'), findsOneWidget);
      expect(find.text('Change distance'), findsNothing);
    });

    testWidgets('the location screens fit a small phone at 200% text size', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await pump(tester, settings: const DiscoverySettings(hasLocation: true), cards: false);
      await tapText(tester, 'Change distance');
      expect(tester.takeException(), isNull);
    });
  });

  group('Me', () {
    testWidgets('changes the distance', (tester) async {
      final fakes = await pump(tester, location: Routes.me);
      await scrollToDistance(tester);
      expect(find.text('Up to 25 miles'), findsOneWidget);
      await tapText(tester, 'Distance');
      await tapText(tester, 'Up to 10 miles');
      expect(fakes.discovery.settings.maxDistanceMiles, 10);
      expect(find.text('Up to 10 miles'), findsOneWidget);
    });

    testWidgets('a distance that isn’t saved says so and stays as it was', (tester) async {
      final fakes = await pump(tester, location: Routes.me);
      await scrollToDistance(tester);
      fakes.discovery.nextFailure = const NetworkFailure();
      await tapText(tester, 'Distance');
      await tapText(tester, 'Up to 10 miles');
      expect(find.text("We couldn't reach Double Dat. Check your connection and try again."), findsOneWidget);
      expect(find.text('Up to 25 miles'), findsOneWidget);
    });

    testWidgets('stops using my location after confirming', (tester) async {
      final fakes = await pump(tester, location: Routes.me, settings: const DiscoverySettings(hasLocation: true));
      await scrollToDistance(tester);
      await tapText(tester, 'Stop using my location');
      await tapText(tester, 'Keep it');
      expect(fakes.discovery.settings.hasLocation, isTrue);

      await tapText(tester, 'Stop using my location');
      await tapText(tester, 'Stop using it');
      expect(fakes.discovery.settings.hasLocation, isFalse);
      expect(find.text('Your location is deleted.'), findsOneWidget);
      expect(find.text('Stop using my location'), findsNothing);
    });

    testWidgets('offers nothing to stop when no location is shared', (tester) async {
      await pump(tester, location: Routes.me);
      await scrollToDistance(tester);
      expect(find.text('Distance'), findsOneWidget);
      expect(find.text('Stop using my location'), findsNothing);
    });
  });
}
