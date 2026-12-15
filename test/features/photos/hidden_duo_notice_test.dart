import 'package:double_dat/core/router/routes.dart';
import 'package:double_dat/features/profile/presentation/me_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_routed.dart';
import '../matching/matching_fixtures.dart';

const _mine = "Other duos can't see you two until you add a photo.";
const _friends = "Other duos can't see you two until Maya adds a photo.";

/// A duo shows in Discover only once both friends have a photo (`private.duo_visible`); these notices say so.
void main() {
  final maya = tacoTwins.partnerId;

  Future<void> pumpAt(WidgetTester tester, String location, {required Map<String, String> mainPaths}) => pumpRouted(
    tester,
    location: location,
    duos: FakeDuosRepository(duos: [tacoTwins]),
    matching: FakeMatchingRepository(
      cards: {
        tacoTwins.duo.id: [jessAndPriya],
      },
    ),
    photos: FakePhotosRepository(mainPaths: mainPaths),
  );

  group('Discover', () {
    testWidgets('asks me to add a photo when I have none, and the button opens Me', (tester) async {
      await pumpAt(tester, Routes.discover, mainPaths: {maya: '$maya/a.jpg'});
      expect(find.text(_mine), findsOneWidget);
      // The deck still shows: I can like duos while hidden.
      expect(find.text('Jess & Priya'), findsOneWidget);

      await tester.tap(find.text('Add a photo'));
      await tester.pumpAndSettle();
      expect(find.byType(MeScreen), findsOneWidget);
    });

    testWidgets('names my friend when only they have no photo, with no button', (tester) async {
      await pumpAt(tester, Routes.discover, mainPaths: {kat.id: '${kat.id}/a.jpg'});
      expect(find.text(_friends), findsOneWidget);
      expect(find.text('Add a photo'), findsNothing);
    });

    testWidgets('asks for my photo first when neither of us has one', (tester) async {
      await pumpAt(tester, Routes.discover, mainPaths: const {});
      expect(find.text(_mine), findsOneWidget);
      expect(find.text(_friends), findsNothing);
    });

    testWidgets('says nothing when we both have a photo', (tester) async {
      await pumpAt(tester, Routes.discover, mainPaths: {kat.id: '${kat.id}/a.jpg', maya: '$maya/a.jpg'});
      expect(find.text(_mine), findsNothing);
      expect(find.text(_friends), findsNothing);
    });
  });

  group('Your duos', () {
    testWidgets('the duo card says when my friend still needs a photo', (tester) async {
      await pumpAt(tester, Routes.duos, mainPaths: {kat.id: '${kat.id}/a.jpg'});
      expect(find.text(_friends), findsOneWidget);
      expect(find.text('Add a photo'), findsNothing);
    });

    testWidgets('the duo card says nothing when we both have a photo', (tester) async {
      await pumpAt(tester, Routes.duos, mainPaths: {kat.id: '${kat.id}/a.jpg', maya: '$maya/a.jpg'});
      expect(find.text(_mine), findsNothing);
      expect(find.text(_friends), findsNothing);
    });
  });
}
