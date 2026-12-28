import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/features/duos/presentation/widgets/avatar_pair.dart';
import 'package:double_dat/features/matching/domain/matching.dart';
import 'package:double_dat/features/matching/presentation/widgets/discover_card.dart';
import 'package:double_dat/features/photos/data/photo_picker.dart';
import 'package:double_dat/features/photos/data/photos_repository.dart';
import 'package:double_dat/features/photos/domain/photo.dart';
import 'package:double_dat/features/photos/presentation/widgets/my_photo_slots.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

const _pending = Photo(id: 'a', path: 'me/a.jpg', position: 1, status: PhotoStatus.pending);
const _approved = Photo(id: 'b', path: 'me/b.jpg', position: 2, status: PhotoStatus.approved);
const _rejected = Photo(id: 'c', path: 'me/c.jpg', position: 3, status: PhotoStatus.rejected);

Widget _slots() => const Scaffold(
  body: Padding(padding: EdgeInsets.all(16), child: MyPhotoSlots()),
);

Future<void> _tapAdd(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Add a photo'));
  await tester.pumpAndSettle();
}

Future<void> _choose(WidgetTester tester, String action) async {
  await tester.tap(find.text(action));
  await tester.pumpAndSettle();
}

void main() {
  group('My photos (D02)', () {
    testWidgets('with no photos, the first slot adds one and the hint asks for a photo', (tester) async {
      await pumpScreen(tester, _slots());

      expect(find.bySemanticsLabel('Add a photo'), findsOneWidget);
      expect(find.textContaining('Add at least one photo of you'), findsOneWidget);
    });

    testWidgets('choosing a photo from the library uploads it and shows it as my main photo', (tester) async {
      final photos = FakePhotosRepository();
      final picker = FakePhotoPicker();
      await pumpScreen(tester, _slots(), photos: photos, picker: picker);

      await _tapAdd(tester);
      await _choose(tester, 'Choose from your photos');

      expect(picker.sources, [PhotoPickSource.library]);
      expect(photos.uploads, hasLength(1));
      expect(find.bySemanticsLabel('Main photo'), findsOneWidget);
      expect(find.text('Your main photo is the one shown first.'), findsOneWidget);
    });

    testWidgets('taking a photo uses the camera', (tester) async {
      final picker = FakePhotoPicker();
      await pumpScreen(tester, _slots(), picker: picker);

      await _tapAdd(tester);
      await _choose(tester, 'Take a photo');

      expect(picker.sources, [PhotoPickSource.camera]);
    });

    testWidgets('cancelling the picker adds nothing', (tester) async {
      final photos = FakePhotosRepository();
      final picker = FakePhotoPicker()..next = null;
      await pumpScreen(tester, _slots(), photos: photos, picker: picker);

      await _tapAdd(tester);
      await _choose(tester, 'Choose from your photos');

      expect(photos.uploads, isEmpty);
      expect(find.bySemanticsLabel('Add a photo'), findsOneWidget);
    });

    testWidgets('no photo access shows how to allow it', (tester) async {
      final picker = FakePhotoPicker()..nextFailure = const PhotoFailure(PhotoProblem.accessDenied);
      await pumpScreen(tester, _slots(), picker: picker);

      await _tapAdd(tester);
      await _choose(tester, 'Choose from your photos');

      expect(find.textContaining('allow it in Settings'), findsOneWidget);
    });

    testWidgets('a refused upload shows a friendly message and keeps the + slot', (tester) async {
      final photos = FakePhotosRepository();
      await pumpScreen(tester, _slots(), photos: photos);
      photos.nextFailure = const PhotoFailure(PhotoProblem.dailyLimit);

      await _tapAdd(tester);
      await _choose(tester, 'Choose from your photos');

      expect(find.textContaining('Try again tomorrow'), findsOneWidget);
      expect(find.bySemanticsLabel('Add a photo'), findsOneWidget);
    });

    testWidgets('with six photos there is no + slot, and only a rejected one is marked', (tester) async {
      await pumpScreen(
        tester,
        _slots(),
        photos: FakePhotosRepository(
          photos: [
            _pending,
            _approved,
            _rejected,
            for (var i = 4; i <= maxPhotos; i++) _approved.copyWith(id: '$i', position: i),
          ],
        ),
      );

      expect(find.bySemanticsLabel('Add a photo'), findsNothing);
      expect(find.bySemanticsLabel('Main photo'), findsOneWidget);
      expect(find.bySemanticsLabel('Photo 2'), findsOneWidget);
      expect(find.bySemanticsLabel('Photo 3, Hidden: not approved'), findsOneWidget);
      expect(find.text('Hidden: not approved'), findsOneWidget);
    });

    testWidgets('removing a photo deletes it and the others close up', (tester) async {
      final photos = FakePhotosRepository(photos: [_pending, _approved]);
      await pumpScreen(tester, _slots(), photos: photos);

      await tester.tap(find.bySemanticsLabel('Main photo'));
      await tester.pumpAndSettle();
      await _choose(tester, 'Remove photo');

      expect(photos.deletedFiles, ['me/a.jpg']);
      expect(find.bySemanticsLabel('Main photo'), findsOneWidget);
      expect(find.bySemanticsLabel('Add a photo'), findsOneWidget);
    });

    testWidgets('making a photo the main photo moves it first', (tester) async {
      final photos = FakePhotosRepository(photos: [_pending, _approved]);
      await pumpScreen(tester, _slots(), photos: photos);

      await tester.tap(find.bySemanticsLabel('Photo 2'));
      await tester.pumpAndSettle();
      await _choose(tester, 'Make main photo');

      expect(photos.photos.map((p) => p.id), ['b', 'a']);
      expect(find.bySemanticsLabel('Main photo'), findsOneWidget);
      expect(find.bySemanticsLabel('Photo 2'), findsOneWidget);
    });

    testWidgets('the main photo offers only Remove', (tester) async {
      await pumpScreen(tester, _slots(), photos: FakePhotosRepository(photos: [_approved.copyWith(position: 1)]));

      await tester.tap(find.bySemanticsLabel('Main photo'));
      await tester.pumpAndSettle();

      expect(find.text('Make main photo'), findsNothing);
      expect(find.text('Remove photo'), findsOneWidget);
    });

    testWidgets('when photos cannot load, it says so and can try again', (tester) async {
      final photos = FakePhotosRepository()..nextFailure = const NetworkFailure();
      await pumpScreen(tester, _slots(), photos: photos);
      await tester.pumpAndSettle();

      expect(find.text('Try again'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Add a photo'), findsOneWidget);
    });

    testWidgets('slots keep 44 pt targets and fit at 200% text size', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpScreen(tester, _slots(), photos: FakePhotosRepository(photos: [_pending]));

      expect(tester.takeException(), isNull);
      final add = tester.getSize(find.bySemanticsLabel('Add a photo'));
      expect(add.width, greaterThanOrEqualTo(44));
      expect(add.height, greaterThanOrEqualTo(44));
    });
  });

  group('Photos on cards', () {
    DiscoverDuo card({String? photo}) => DiscoverDuo(
      duoId: 'd1',
      color: 'blue',
      members: [
        DuoMember(firstName: 'Jess', photo: photo),
        const DuoMember(firstName: 'Sam'),
      ],
    );

    Widget onScreen(DiscoverDuo duo) => Scaffold(
      body: SingleChildScrollView(
        child: DiscoverCard(card: duo, onMore: () {}),
      ),
    );

    testWidgets('a Discover card shows a member\'s main photo', (tester) async {
      await pumpScreen(tester, onScreen(card(photo: 'p1/a.jpg')));
      await tester.pumpAndSettle();

      expect(find.byType(Image), findsOneWidget);
      expect(find.text('S'), findsOneWidget, reason: 'Sam has no photo yet, so their initial stays');
    });

    testWidgets('without a photo the card shows initials', (tester) async {
      await pumpScreen(tester, onScreen(card()));
      await tester.pumpAndSettle();

      expect(find.byType(Image), findsNothing);
      expect(find.text('J'), findsOneWidget);
    });

    testWidgets('an avatar pair shows the photos I may see', (tester) async {
      await pumpScreen(
        tester,
        const Scaffold(
          body: AvatarPair(first: 'K', second: 'M', firstId: 'kat', secondId: 'maya'),
        ),
        photos: FakePhotosRepository(mainPaths: {'kat': 'kat/a.jpg'}),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Image), findsOneWidget);
      expect(find.text('M'), findsOneWidget);
    });
  });

  group('Photo errors', () {
    test('server refusals become typed failures', () {
      Failure map(String code, String message) => mapPhotoException(PostgrestException(message: message, code: code));

      expect(map('23514', 'too many photos'), const PhotoFailure(PhotoProblem.tooMany));
      expect(map('54000', 'too many photos today'), const PhotoFailure(PhotoProblem.dailyLimit));
      expect(map('22023', 'photo not uploaded'), const PhotoFailure(PhotoProblem.invalid));
      expect(map('42501', 'photo not found'), const PhotoFailure(PhotoProblem.notFound));
      expect(map('42501', 'not signed in'), isA<NotSignedInFailure>());
      expect(map('XX000', 'boom'), isA<UnknownFailure>());
    });

    test('storage refusals become typed failures', () {
      Failure map(String status) => mapStorageException(StorageException('no', statusCode: status));

      expect(map('413'), const PhotoFailure(PhotoProblem.invalid));
      expect(map('415'), const PhotoFailure(PhotoProblem.invalid));
      expect(map('403'), isA<NotSignedInFailure>());
      expect(map('500'), isA<UnknownFailure>());
    });
  });
}
