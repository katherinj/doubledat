import 'dart:async';
import 'dart:typed_data';

import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/core/telemetry/analytics.dart';
import 'package:double_dat/features/location/data/device_location.dart';
import 'package:double_dat/features/profile/domain/profile.dart';
import 'package:double_dat/features/profile/presentation/profile_setup_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

final _today = DateTime(2026, 12, 13);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String text) => _tap(tester, find.text(text));

Future<void> _type(WidgetTester tester, String key, String text) async {
  await tester.enterText(find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(EditableText)), text);
  await tester.pumpAndSettle();
}

void _seesHeading(String heading) => expect(find.bySemanticsLabel(heading), findsOneWidget);

/// The fakes behind one setup, and how to answer each step.
class _Setup {
  _Setup(this.tester);

  final WidgetTester tester;
  final auth = FakeAuthRepository(signedInAs: 'user-1');
  final profiles = FakeProfileRepository();
  final photos = FakePhotosRepository();
  final picker = FakePhotoPicker();
  final attestation = FakeAttestationRepository();
  final cities = FakeCityLookup();
  final device = FakeDeviceLocation();

  Future<void> open() async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pumpScreen(
      tester,
      ProfileSetupScreen(clock: () => _today),
      auth: auth,
      profiles: profiles,
      photos: photos,
      picker: picker,
      attestation: attestation,
      cities: cities,
      device: device,
    );
  }

  Future<void> next() => _tapText(tester, 'Continue');

  Future<void> birthday(String month, String day, String year) async {
    await _type(tester, 'birthMonth', month);
    await _type(tester, 'birthDay', day);
    await _type(tester, 'birthYear', year);
  }

  Future<void> toGender() async {
    await open();
    await _type(tester, 'firstName', ' Kat ');
    await birthday('12', '14', '2001');
    await next();
    await _tapText(tester, "Yes, that's me");
  }

  Future<void> toHeight() async {
    await toGender();
    await _tapText(tester, 'Woman');
    await next();
  }

  Future<void> toLocation() async {
    await toHeight();
    await next();
  }

  Future<void> toPhotos() async {
    await toLocation();
    await _type(tester, 'city', 'austin');
    await next();
  }

  Future<void> addPhoto(int marker) async {
    picker.next = Uint8List.fromList([marker]);
    await _tap(tester, find.bySemanticsLabel('Add a photo'));
    await _tapText(tester, 'Choose from your photos');
  }

  Future<void> toLifestyle() async {
    await toPhotos();
    await addPhoto(1);
    await addPhoto(2);
    await next();
  }

  Future<void> toInterests() async {
    await toLifestyle();
    await next();
  }

  Future<void> toPrompts() async {
    await toInterests();
    await next();
  }

  Future<void> answerPrompt(String prompt, String answer) async {
    await _tapText(tester, 'Pick a prompt');
    await _tapText(tester, prompt);
    await _type(tester, 'promptAnswer', answer);
    await _tapText(tester, 'Save answer');
  }

  Future<void> toMeet() async {
    await toPrompts();
    await answerPrompt('Our ideal double date is…', 'Mini golf, then tacos');
    await _tapText(tester, 'Finish profile');
  }

  Future<void> toGoal() async {
    await toMeet();
    await _tapText(tester, 'Men');
    await next();
    await next();
    await _tapText(tester, 'Something fun');
  }

  Future<void> finish() async {
    await toGoal();
    await _tapText(tester, 'Done');
  }
}

void main() {
  testWidgets('the birthday is typed from the left, and its example text goes away only while in the box', (
    tester,
  ) async {
    final setup = _Setup(tester);
    await setup.open();
    final month = find.descendant(of: find.byKey(const ValueKey('birthMonth')), matching: find.byType(EditableText));
    expect(tester.widget<EditableText>(month).textAlign, TextAlign.start);
    expect(find.text('MM'), findsOneWidget);
    await _tap(tester, month);
    expect(find.text('MM'), findsNothing);
    expect(find.text('DD'), findsOneWidget);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(find.text('MM'), findsOneWidget);
  });

  testWidgets('answering every step saves them all together at the end', (tester) async {
    final setup = _Setup(tester);
    await setup.toLifestyle();
    await _tapText(tester, 'Socially');
    await _tapText(tester, 'Want someday');
    await setup.next();
    await _tapText(tester, 'Karaoke');
    await _tapText(tester, 'Coffee');
    expect(find.text('2 of 5 picked'), findsOneWidget);
    await setup.next();
    await setup.answerPrompt('Our ideal double date is…', 'Mini golf, then tacos');
    await _tapText(tester, 'Finish profile');
    await _tapText(tester, 'Open to everyone');
    await setup.next();
    await setup.next();
    await _tapText(tester, 'Something fun');
    expect(setup.profiles.saved, isEmpty, reason: 'nothing is saved before the last step');
    await _tapText(tester, 'Done');

    final saved = setup.profiles.saved.single;
    expect(saved.firstName.trim(), 'Kat');
    expect(saved.birthdate, DateTime(2001, 12, 14));
    expect(saved.genderIdentity, [GenderKeys.woman]);
    expect(saved.showGender, isTrue);
    expect(saved.heightCm, 168);
    expect((saved.city, saved.coordinates), (FakeCityLookup.place.name, FakeCityLookup.place.coordinates));
    expect(saved.lifestyle, {LifestyleTopic.drinking: 'socially', LifestyleTopic.kids: 'want'});
    expect(saved.interests, ['karaoke', 'coffee']);
    expect(saved.prompts, [const PromptAnswer(prompt: 'ideal_double_date', answer: 'Mini golf, then tacos')]);
    expect(saved.interestedIn, GenderKeys.all);
    expect((saved.ageMin, saved.ageMax, saved.maxDistanceMiles), (25, 34, 25));
    expect(saved.lookingFor, 'fun');
    expect(setup.photos.uploads.map((b) => b.single), [1, 2]);
  });

  group('about you', () {
    testWidgets('a valid birthday asks if the age is right, once per birthday', (tester) async {
      final setup = _Setup(tester);
      await setup.open();
      await _type(tester, 'firstName', 'Kat');
      await setup.birthday('12', '14', '2001');
      await setup.next();
      // Their birthday is tomorrow, so they're still 24.
      _seesHeading("You're 24?");
      expect(find.text("Born Dec 14, 2001. You can't change this later."), findsOneWidget);

      await _tapText(tester, 'Fix my birthday');
      _seesHeading('Tell us about you');
      await setup.birthday('12', '13', '2001');
      await setup.next();
      _seesHeading("You're 25?");
      await _tapText(tester, "Yes, that's me");
      _seesHeading('How do you identify?');

      await _tap(tester, find.byTooltip('Back'));
      await setup.next();
      _seesHeading('How do you identify?');
    });

    testWidgets('someone under 18 sees the age rule, not the question', (tester) async {
      final setup = _Setup(tester);
      await setup.open();
      await _type(tester, 'firstName', 'Kat');
      await setup.birthday('12', '14', '2008');
      await setup.next();
      expect(find.text("Yes, that's me"), findsNothing);
      _seesHeading('Tell us about you');
    });

    testWidgets('the age question fits a small phone at 200% text size', (tester) async {
      final setup = _Setup(tester);
      await setup.open();
      await _type(tester, 'firstName', 'Kat');
      await setup.birthday('12', '14', '2001');
      tester.view.physicalSize = const Size(1080, 1920);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpAndSettle();
      await setup.next();
      expect(find.text("Yes, that's me"), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('continuing without a name shows the name error and stays', (tester) async {
      final setup = _Setup(tester);
      await setup.open();
      await setup.next();
      expect(find.text('Enter your first name (up to 40 characters).'), findsOneWidget);
      _seesHeading('Tell us about you');
    });

    testWidgets('a date that does not exist asks for the birthday again', (tester) async {
      final setup = _Setup(tester);
      await setup.open();
      await _type(tester, 'firstName', 'Kat');
      await setup.birthday('02', '30', '2000');
      await setup.next();
      expect(find.text('Enter your birthday as month, day and year.'), findsOneWidget);
    });

    testWidgets('someone one day short of 18 cannot go on', (tester) async {
      final setup = _Setup(tester);
      await setup.open();
      await _type(tester, 'firstName', 'Kat');
      await setup.birthday('12', '14', '2008');
      await setup.next();
      expect(find.text('You need to be 18 or older to use Double Dat.'), findsOneWidget);
      _seesHeading('Tell us about you');
    });

    testWidgets('going back from the first step signs out', (tester) async {
      final setup = _Setup(tester);
      await setup.open();
      await _tap(tester, find.byTooltip('Use another account'));
      expect(setup.auth.currentUserId, isNull);
    });
  });

  testWidgets('going back keeps every answer', (tester) async {
    final setup = _Setup(tester);
    await setup.toHeight();
    await _tap(tester, find.byTooltip('Back'));
    _seesHeading('How do you identify?');
    await _tap(tester, find.byTooltip('Back'));
    expect(find.text(' Kat '), findsOneWidget);
    expect(find.text('2001'), findsOneWidget);
    await setup.next();
    await setup.next();
    _seesHeading('How tall are you?');
  });

  testWidgets('the system back gesture goes back one step', (tester) async {
    final setup = _Setup(tester);
    await setup.toHeight();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    _seesHeading('How do you identify?');
  });

  group('gender', () {
    testWidgets('own words are added next to one of the three', (tester) async {
      final setup = _Setup(tester);
      await setup.toGender();
      await _tapText(tester, 'Add your own words');
      await tester.enterText(find.byType(TextField).last, 'Genderfluid');
      await _tapText(tester, 'Add');
      await setup.next();
      expect(find.text('Pick at least one of Woman, Man or Nonbinary, so we know who to show you to.'), findsOneWidget);
      await _tapText(tester, 'Nonbinary');
      await setup.next();
      _seesHeading('How tall are you?');
    });
  });

  group('height', () {
    testWidgets('sliding the ruler changes the height, in either unit', (tester) async {
      final setup = _Setup(tester);
      await setup.toHeight();
      expect(find.text('5′ 6″'), findsOneWidget);
      expect(find.text('168 cm'), findsOneWidget);
      // Enough past the touch slop for two ticks.
      await tester.drag(find.byKey(const ValueKey('inches')), const Offset(-26, 0), touchSlopX: 0);
      await tester.pumpAndSettle();
      expect(find.text('5′ 8″'), findsOneWidget);
      expect(find.text('173 cm'), findsOneWidget);

      await _tapText(tester, 'cm');
      expect(find.text('173 cm'), findsOneWidget, reason: 'switching units keeps the height');
      await tester.drag(find.byKey(const ValueKey('cm')), const Offset(13, 0), touchSlopX: 0);
      await tester.pumpAndSettle();
      expect(find.text('172 cm'), findsOneWidget);
      expect(find.text('5 ft 8 in'), findsOneWidget);
    });

    testWidgets('screen readers hear the height and change it by one', (tester) async {
      final semantics = tester.ensureSemantics();
      final setup = _Setup(tester);
      await setup.toHeight();
      final ruler = tester.getSemantics(find.bySemanticsLabel('Height'));
      expect(ruler, isSemantics(value: '5 ft 6 in', hasIncreaseAction: true, hasDecreaseAction: true));
      tester.semantics.increase(find.semantics.byLabel('Height'));
      await tester.pumpAndSettle();
      expect(find.text('5′ 7″'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('location', () {
    testWidgets('my current location fills in the city', (tester) async {
      final setup = _Setup(tester);
      await setup.toLocation();
      await _tapText(tester, 'Use my current location');
      expect(find.text('Austin, TX'), findsOneWidget);
      await setup.next();
      _seesHeading('Add your photos');
      expect(setup.cities.searched, isEmpty, reason: 'the place is already known');
    });

    testWidgets('saying no to location still lets me type my city', (tester) async {
      final setup = _Setup(tester);
      setup.device
        ..state = LocationAccess.askable
        ..answer = LocationAccess.blocked;
      await setup.toLocation();
      await _tapText(tester, 'Use my current location');
      expect(
        find.text("Double Dat can't see your location. Type your city instead, or turn location on in Settings."),
        findsOneWidget,
      );
      await _type(tester, 'city', 'austin');
      await setup.next();
      _seesHeading('Add your photos');
    });

    testWidgets('a city nobody can find shows a message and stays', (tester) async {
      final setup = _Setup(tester);
      setup.cities.failure = const LocationFailure(LocationProblem.cityNotFound);
      await setup.toLocation();
      await _type(tester, 'city', 'asdfgh');
      await setup.next();
      expect(
        find.text("We couldn't find that city. Check the spelling and your connection, then try again."),
        findsOneWidget,
      );
      _seesHeading('Where do you live?');
    });
  });

  group('photos', () {
    testWidgets('two photos are needed to go on', (tester) async {
      final setup = _Setup(tester);
      await setup.toPhotos();
      await setup.addPhoto(1);
      await setup.next();
      expect(find.text('Add at least 2 photos.'), findsOneWidget);
      await setup.addPhoto(2);
      expect(find.text('Add at least 2 photos.'), findsNothing);
      await setup.next();
      _seesHeading('Your lifestyle');
      expect(setup.photos.uploads, isEmpty, reason: 'nothing uploads before the profile exists');
    });

    testWidgets('making a photo the main one uploads it first, and a removed one never uploads', (tester) async {
      final setup = _Setup(tester);
      await setup.toPhotos();
      await setup.addPhoto(1);
      await setup.addPhoto(2);
      await setup.addPhoto(3);
      await _tap(tester, find.bySemanticsLabel('Photo 3'));
      await _tapText(tester, 'Make main photo');
      await _tap(tester, find.bySemanticsLabel('Photo 2'));
      await _tapText(tester, 'Remove photo');
      await setup.next();
      await _finishFromLifestyle(setup);
      expect(setup.photos.uploads.map((b) => b.single), [3, 2]);
    });

    testWidgets('holding and dragging a photo moves it', (tester) async {
      final setup = _Setup(tester);
      await setup.toPhotos();
      await setup.addPhoto(1);
      await setup.addPhoto(2);
      final drag = await tester.startGesture(tester.getCenter(find.bySemanticsLabel('Photo 2')));
      await tester.pump(const Duration(seconds: 1));
      await drag.moveTo(tester.getCenter(find.bySemanticsLabel('Main photo')));
      await tester.pump();
      await drag.up();
      await tester.pumpAndSettle();
      await setup.next();
      await _finishFromLifestyle(setup);
      expect(setup.photos.uploads.map((b) => b.single), [2, 1]);
    });

    testWidgets('no photo access shows how to allow it', (tester) async {
      final setup = _Setup(tester);
      await setup.toPhotos();
      setup.picker.nextFailure = const PhotoFailure(PhotoProblem.accessDenied);
      await setup.addPhoto(1);
      expect(find.text("Double Dat can't open your photos. You can allow it in Settings."), findsOneWidget);
    });
  });

  testWidgets('skipping lifestyle leaves out what was picked', (tester) async {
    final setup = _Setup(tester);
    await setup.toLifestyle();
    await _tapText(tester, 'Socially');
    await _tapText(tester, 'Skip for now');
    _seesHeading('What are you into?');
    await setup.next();
    await _finishFromPrompts(setup);
    expect(setup.profiles.saved.single.lifestyle, isEmpty);
  });

  testWidgets('a sixth interest cannot be picked until one is taken off', (tester) async {
    final setup = _Setup(tester);
    await setup.toInterests();
    for (final interest in ['Brunch', 'Karaoke', 'Hiking', 'Concerts', 'Bowling', 'Yoga']) {
      await _tapText(tester, interest);
    }
    expect(find.text('5 of 5 picked'), findsOneWidget);
    await _tapText(tester, 'Brunch');
    await _tapText(tester, 'Yoga');
    await setup.next();
    await _finishFromPrompts(setup);
    expect(setup.profiles.saved.single.interests, ['karaoke', 'hiking', 'concerts', 'bowling', 'yoga']);
  });

  group('prompts', () {
    testWidgets('one answered prompt is needed', (tester) async {
      final setup = _Setup(tester);
      await setup.toPrompts();
      await _tapText(tester, 'Finish profile');
      expect(find.text('Answer at least 1 prompt.'), findsOneWidget);
    });

    testWidgets('an answer can be changed or removed, and a used prompt is not offered twice', (tester) async {
      final setup = _Setup(tester);
      await setup.toPrompts();
      await setup.answerPrompt('My hidden talent is…', 'Juggling');
      await _tapText(tester, 'Pick a prompt');
      expect(find.text('My hidden talent is…'), findsOneWidget, reason: 'only on its card');
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      await _tapText(tester, 'Juggling');
      await _type(tester, 'promptAnswer', 'Whistling');
      await _tapText(tester, 'Save answer');
      expect(find.text('Whistling'), findsOneWidget);

      await _tapText(tester, 'Whistling');
      await _tapText(tester, 'Remove this prompt');
      expect(find.text('Whistling'), findsNothing);
    });

    testWidgets('three answers are the most', (tester) async {
      final setup = _Setup(tester);
      await setup.toPrompts();
      await setup.answerPrompt('My hidden talent is…', 'Juggling');
      await setup.answerPrompt('My duo is known for…', 'Being late');
      await setup.answerPrompt("I'll never say no to…", 'Dumplings');
      expect(find.text('Pick a prompt'), findsNothing);
    });
  });

  testWidgets('"Open to everyone" picks and clears all three', (tester) async {
    final setup = _Setup(tester);
    await setup.toMeet();
    await _tapText(tester, 'Open to everyone');
    await _tapText(tester, 'Open to everyone');
    await setup.next();
    expect(find.text("Pick who you'd like to meet."), findsOneWidget);
  });

  testWidgets('distance moves between the choices the server accepts', (tester) async {
    final setup = _Setup(tester);
    await setup.toMeet();
    await _tapText(tester, 'Men');
    await setup.next();
    expect(find.text('25 miles'), findsOneWidget);
    await tester.drag(find.byType(Slider), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.text('100 miles'), findsOneWidget);
  });

  group('saving', () {
    testWidgets('shows a spinner while saving', (tester) async {
      final setup = _Setup(tester);
      await setup.toGoal();
      final gate = setup.profiles.saveGate = Completer<void>();
      await tester.tap(find.text('Done'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('an answer the server refuses opens its step with the message', (tester) async {
      final setup = _Setup(tester);
      setup.profiles.saveFailure = const ValidationFailure(ProfileField.under18);
      await setup.finish();
      _seesHeading('Tell us about you');
      expect(find.text('You need to be 18 or older to use Double Dat.'), findsOneWidget);
    });

    testWidgets('a network failure shows the connection message and keeps every answer', (tester) async {
      final setup = _Setup(tester);
      setup.profiles.saveFailure = const NetworkFailure();
      await setup.finish();
      expect(find.text("We couldn't reach Double Dat. Check your connection and try again."), findsOneWidget);
      setup.profiles.saveFailure = null;
      await _tapText(tester, 'Done');
      expect(setup.profiles.saved.single.lookingFor, 'fun');
    });

    testWidgets('if a photo fails, the profile is kept and only the rest upload on retry', (tester) async {
      final setup = _Setup(tester);
      await setup.toGoal();
      setup.photos.nextFailure = const NetworkFailure();
      await _tapText(tester, 'Done');
      expect(
        find.text(
          "Your profile is saved, but a photo didn't upload. Try again, or skip it and add photos later from Me.",
        ),
        findsOneWidget,
      );
      await _tapText(tester, 'Done');
      expect(setup.profiles.saved, hasLength(1));
      expect(setup.photos.uploads.map((b) => b.single), [1, 2]);
      expect(find.text('Skip photos for now'), findsNothing);
      expect(trackedEvents(tester), [AnalyticsEvent.profileCompleted]);
    });

    testWidgets('skipping photos after a failed upload leaves setup without an error', (tester) async {
      final setup = _Setup(tester);
      await setup.toGoal();
      setup.photos.nextFailure = const NetworkFailure();
      await _tapText(tester, 'Done');
      await _tapText(tester, 'Skip photos for now');
      expect(find.text('Skip photos for now'), findsNothing);
      expect(setup.photos.uploads, isEmpty);
    });
  });

  group('device check', () {
    const notVerified =
        "We couldn't confirm this phone is running the Double Dat app. Update the app from the App Store or "
        'Google Play, then try again.';

    testWidgets('the device is checked once before the profile is saved', (tester) async {
      final setup = _Setup(tester);
      await setup.finish();
      expect(setup.attestation.calls, 1);
      expect(setup.profiles.saved, hasLength(1));
    });

    testWidgets('a failed device check still tries to save, since the server decides', (tester) async {
      final setup = _Setup(tester);
      setup.attestation.failure = const DeviceNotVerifiedFailure();
      await setup.finish();
      expect(setup.profiles.saved, hasLength(1));
      expect(find.text(notVerified), findsNothing);
    });

    testWidgets('when the server needs a device check, the person is told to update the app', (tester) async {
      final setup = _Setup(tester);
      setup.attestation.failure = const DeviceNotVerifiedFailure();
      setup.profiles.saveFailure = const DeviceNotVerifiedFailure();
      await setup.finish();
      expect(find.text(notVerified), findsOneWidget);
    });

    testWidgets('no connection during the device check saves nothing', (tester) async {
      final setup = _Setup(tester);
      setup.attestation.failure = const NetworkFailure();
      await setup.finish();
      expect(find.text("We couldn't reach Double Dat. Check your connection and try again."), findsOneWidget);
      expect(setup.profiles.saved, isEmpty);
    });
  });
}

Future<void> _finishFromLifestyle(_Setup setup) async {
  await setup.next();
  await setup.next();
  await _finishFromPrompts(setup);
}

Future<void> _finishFromPrompts(_Setup setup) async {
  final tester = setup.tester;
  await setup.answerPrompt('Our ideal double date is…', 'Mini golf');
  await _tapText(tester, 'Finish profile');
  await _tapText(tester, 'Men');
  await setup.next();
  await setup.next();
  await _tapText(tester, 'Something fun');
  await _tapText(tester, 'Done');
}
