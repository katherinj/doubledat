import 'dart:async';
import 'dart:typed_data';

import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/core/telemetry/analytics.dart';
import 'package:double_dat/features/profile/domain/profile.dart';
import 'package:double_dat/features/profile/presentation/profile_setup_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

final _today = DateTime(2026, 12, 13);

Future<void> _pickBirthday(WidgetTester tester, {required int day}) async {
  await tester.tap(find.byKey(const ValueKey('birthday')));
  await tester.pumpAndSettle();
  await tester.tap(find.text('$day'));
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await tester.pump();
}

void main() {
  Future<FakeProfileRepository> pump(
    WidgetTester tester, {
    FakeProfileRepository? profiles,
    FakePhotosRepository? photos,
    FakePhotoPicker? picker,
    FakeAttestationRepository? attestation,
  }) async {
    final repo = profiles ?? FakeProfileRepository();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pumpScreen(
      tester,
      ProfileSetupScreen(clock: () => _today),
      profiles: repo,
      photos: photos,
      picker: picker,
      attestation: attestation,
    );
    return repo;
  }

  Future<void> fillRequired(WidgetTester tester) async {
    await tester.enterText(find.byKey(const ValueKey('firstName')), 'Kat');
    await _pickBirthday(tester, day: 14);
  }

  Future<void> addPhoto(WidgetTester tester, FakePhotoPicker picker, int marker) async {
    picker.next = Uint8List.fromList([marker]);
    await tester.tap(find.bySemanticsLabel('Add a photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose from your photos'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows every section of the profile form', (tester) async {
    await pump(tester);
    for (final text in ['Your profile', 'First name', 'Birthday', 'Pronouns', 'I am', 'Interested in dating']) {
      expect(find.text(text), findsOneWidget);
    }
    await tester.ensureVisible(find.text('Age range'));
    expect(find.text('24–32'), findsOneWidget);
  });

  testWidgets('saving without a name shows the name error and saves nothing', (tester) async {
    final repo = await pump(tester);
    await _tapText(tester, 'Save profile');
    expect(find.text('Enter your first name (up to 40 characters).'), findsOneWidget);
    expect(repo.saved, isEmpty);
  });

  testWidgets('someone under 18 sees the age error and nothing is saved', (tester) async {
    final repo = await pump(tester);
    await tester.enterText(find.byKey(const ValueKey('firstName')), 'Kat');
    await tester.tap(find.byKey(const ValueKey('birthday')));
    await tester.pumpAndSettle();
    // Switch the picker to typing and enter a date one day short of 18.
    await tester.tap(find.byTooltip('Switch to input'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '12/14/2008');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await _tapText(tester, 'Save profile');
    expect(find.text('You need to be 18 or older to use Double Dat.'), findsOneWidget);
    expect(repo.saved, isEmpty);
  });

  testWidgets('saves the name, birthday, chips and age range', (tester) async {
    final repo = await pump(tester);
    await tester.enterText(find.byKey(const ValueKey('firstName')), ' Kat ');
    await _pickBirthday(tester, day: 14);
    await _tapText(tester, 'she/her');
    await _tapText(tester, 'Woman');
    await _tapText(tester, 'Everyone');
    await _tapText(tester, 'Save profile');
    await tester.pumpAndSettle();

    expect(repo.saved, hasLength(1));
    final draft = repo.saved.single;
    expect(draft.firstName, 'Kat');
    expect(draft.birthdate, DateTime(2001, 12, 14));
    expect(draft.pronouns, ['she/her']);
    expect(draft.genderIdentity, [GenderKeys.woman]);
    expect(draft.interestedIn, GenderKeys.all);
    expect((draft.ageMin, draft.ageMax), (24, 32));
    expect(draft.bio, isNull);
  });

  testWidgets('a bio is saved trimmed', (tester) async {
    final repo = await pump(tester);
    await fillRequired(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('bio')));
    await tester.enterText(find.byKey(const ValueKey('bio')), '  Karaoke first, questions later  ');
    await _tapText(tester, 'Save profile');
    await tester.pumpAndSettle();
    expect(repo.saved.single.bio, 'Karaoke first, questions later');
  });

  testWidgets('photos are optional: the slots show the hint and saving works without them', (tester) async {
    final photos = FakePhotosRepository();
    final repo = await pump(tester, photos: photos);
    expect(find.text('Optional for now. Other duos see you two once you both have a photo.'), findsOneWidget);
    await fillRequired(tester);
    await _tapText(tester, 'Save profile');
    await tester.pumpAndSettle();
    expect(repo.saved, hasLength(1));
    expect(photos.uploads, isEmpty);
  });

  testWidgets('photos chosen during setup upload in order once the profile is saved', (tester) async {
    final photos = FakePhotosRepository();
    final picker = FakePhotoPicker();
    final repo = await pump(tester, photos: photos, picker: picker);
    await addPhoto(tester, picker, 1);
    await addPhoto(tester, picker, 2);
    expect(photos.uploads, isEmpty, reason: 'nothing uploads before the profile exists');

    // Make the second photo the main one.
    await tester.tap(find.bySemanticsLabel('Photo 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Make main photo'));
    await tester.pumpAndSettle();

    await fillRequired(tester);
    await _tapText(tester, 'Save profile');
    await tester.pumpAndSettle();
    expect(repo.saved, hasLength(1));
    expect(photos.uploads.map((b) => b.single), [2, 1]);
  });

  testWidgets('a removed photo is not uploaded', (tester) async {
    final photos = FakePhotosRepository();
    final picker = FakePhotoPicker();
    await pump(tester, photos: photos, picker: picker);
    await addPhoto(tester, picker, 1);
    await addPhoto(tester, picker, 2);
    await tester.tap(find.bySemanticsLabel('Main photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove photo'));
    await tester.pumpAndSettle();

    await fillRequired(tester);
    await _tapText(tester, 'Save profile');
    await tester.pumpAndSettle();
    expect(photos.uploads.map((b) => b.single), [2]);
  });

  testWidgets('if a photo fails to upload, the profile is kept and only the rest upload on retry', (tester) async {
    final photos = FakePhotosRepository();
    final picker = FakePhotoPicker();
    final repo = await pump(tester, photos: photos, picker: picker);
    await addPhoto(tester, picker, 1);
    await addPhoto(tester, picker, 2);
    await fillRequired(tester);
    photos.nextFailure = const NetworkFailure();
    await _tapText(tester, 'Save profile');
    await tester.pumpAndSettle();

    expect(repo.saved, hasLength(1));
    expect(
      find.text(
        "Your profile is saved, but a photo didn't upload. Try again, or skip it and add photos later from Me.",
      ),
      findsOneWidget,
    );
    expect(find.text('Skip photos for now'), findsOneWidget);

    await _tapText(tester, 'Save profile');
    await tester.pumpAndSettle();
    expect(photos.uploads.map((b) => b.single), [1, 2]);
    expect(find.text('Skip photos for now'), findsNothing);
  });

  testWidgets('skipping photos after a failed upload leaves setup without an error', (tester) async {
    final photos = FakePhotosRepository();
    final picker = FakePhotoPicker();
    await pump(tester, photos: photos, picker: picker);
    await addPhoto(tester, picker, 1);
    await fillRequired(tester);
    photos.nextFailure = const NetworkFailure();
    await _tapText(tester, 'Save profile');
    await tester.pumpAndSettle();

    await _tapText(tester, 'Skip photos for now');
    await tester.pumpAndSettle();
    expect(find.text('Skip photos for now'), findsNothing);
    expect(photos.uploads, isEmpty);
  });

  testWidgets('saving a profile counts profileCompleted once, even when photos are retried', (tester) async {
    final photos = FakePhotosRepository();
    final picker = FakePhotoPicker();
    await pump(tester, photos: photos, picker: picker);
    await addPhoto(tester, picker, 1);
    await fillRequired(tester);
    photos.nextFailure = const NetworkFailure();
    await _tapText(tester, 'Save profile');
    await tester.pumpAndSettle();
    await _tapText(tester, 'Save profile');
    await tester.pumpAndSettle();
    expect(trackedEvents(tester), [AnalyticsEvent.profileCompleted]);
  });

  testWidgets('"Everyone" selects and clears all three options', (tester) async {
    final repo = await pump(tester);
    await tester.enterText(find.byKey(const ValueKey('firstName')), 'Kat');
    await _pickBirthday(tester, day: 14);
    await _tapText(tester, 'Everyone');
    await _tapText(tester, 'Everyone');
    await _tapText(tester, 'Men');
    await _tapText(tester, 'Save profile');
    await tester.pumpAndSettle();
    expect(repo.saved.single.interestedIn, [GenderKeys.man]);
  });

  testWidgets('a self-described identity is added and selected', (tester) async {
    final repo = await pump(tester);
    await tester.enterText(find.byKey(const ValueKey('firstName')), 'Sam');
    await _pickBirthday(tester, day: 14);
    await _tapText(tester, '+ Self-describe');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Genderfluid');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Genderfluid'), findsOneWidget);
    await _tapText(tester, 'Save profile');
    await tester.pumpAndSettle();
    expect(repo.saved.single.genderIdentity, ['Genderfluid']);
  });

  testWidgets('shows a spinner while saving', (tester) async {
    final repo = FakeProfileRepository()..saveGate = Completer<void>();
    await pump(tester, profiles: repo);
    await tester.enterText(find.byKey(const ValueKey('firstName')), 'Kat');
    await _pickBirthday(tester, day: 14);
    await _tapText(tester, 'Save profile');
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    repo.saveGate!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('a server rejection shows a friendly message', (tester) async {
    final repo = FakeProfileRepository()..saveFailure = const ValidationFailure(ProfileField.under18);
    await pump(tester, profiles: repo);
    await tester.enterText(find.byKey(const ValueKey('firstName')), 'Kat');
    await _pickBirthday(tester, day: 14);
    await _tapText(tester, 'Save profile');
    await tester.pumpAndSettle();
    expect(find.text('You need to be 18 or older to use Double Dat.'), findsOneWidget);
  });

  testWidgets('a network failure while saving shows the connection message', (tester) async {
    final repo = FakeProfileRepository()..saveFailure = const NetworkFailure();
    await pump(tester, profiles: repo);
    await tester.enterText(find.byKey(const ValueKey('firstName')), 'Kat');
    await _pickBirthday(tester, day: 14);
    await _tapText(tester, 'Save profile');
    await tester.pumpAndSettle();
    expect(find.text("We couldn't reach Double Dat. Check your connection and try again."), findsOneWidget);
  });

  group('device check', () {
    const notVerified =
        "We couldn't confirm this phone is running the Double Dat app. Update the app from the App Store or "
        'Google Play, then try again.';

    Future<void> saveProfile(WidgetTester tester) async {
      await fillRequired(tester);
      await _tapText(tester, 'Save profile');
      await tester.pumpAndSettle();
    }

    testWidgets('the device is checked once before the profile is saved', (tester) async {
      final attestation = FakeAttestationRepository();
      final repo = await pump(tester, attestation: attestation);
      await saveProfile(tester);
      expect(attestation.calls, 1);
      expect(repo.saved, hasLength(1));
    });

    testWidgets('a failed device check still tries to save, since the server decides', (tester) async {
      final attestation = FakeAttestationRepository()..failure = const DeviceNotVerifiedFailure();
      final repo = await pump(tester, attestation: attestation);
      await saveProfile(tester);
      expect(repo.saved, hasLength(1));
      expect(find.text(notVerified), findsNothing);
    });

    testWidgets('when the server needs a device check, the person is told to update the app', (tester) async {
      final attestation = FakeAttestationRepository()..failure = const DeviceNotVerifiedFailure();
      final repo = FakeProfileRepository()..saveFailure = const DeviceNotVerifiedFailure();
      await pump(tester, profiles: repo, attestation: attestation);
      await saveProfile(tester);
      expect(find.text(notVerified), findsOneWidget);
    });

    testWidgets('no connection during the device check shows the connection message and saves nothing', (tester) async {
      final attestation = FakeAttestationRepository()..failure = const NetworkFailure();
      final repo = await pump(tester, attestation: attestation);
      await saveProfile(tester);
      expect(find.text("We couldn't reach Double Dat. Check your connection and try again."), findsOneWidget);
      expect(repo.saved, isEmpty);
    });
  });
}
