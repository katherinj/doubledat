import 'dart:async';

import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/core/router/routes.dart';
import 'package:double_dat/core/widgets/sticker/dd_sticker_choice.dart';
import 'package:double_dat/features/location/domain/discovery_settings.dart';
import 'package:double_dat/features/profile/domain/profile.dart';
import 'package:double_dat/features/profile/presentation/edit_profile_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/pump_routed.dart';

const _me = Profile(
  id: FakeAuthRepository.userIdForEmail,
  firstName: 'Kat',
  pronouns: ['she/her', 'xe/xem'],
  genderIdentity: [GenderKeys.woman, 'genderfluid'],
  interestedIn: [GenderKeys.man],
  ageMin: 25,
  ageMax: 35,
  bio: 'Mini golf champion',
  city: 'Austin, TX',
  heightCm: 173,
  drinking: 'socially',
  interests: ['karaoke'],
  prompts: [PromptAnswer(prompt: 'hidden_talent', answer: 'Juggling')],
);

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  Future<FakeProfileRepository> openEdit(
    WidgetTester tester, {
    FakeProfileRepository? profiles,
    FakeCityLookup? cities,
  }) async {
    final repo = profiles ?? FakeProfileRepository(profile: _me);
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pumpRouted(
      tester,
      location: Routes.me,
      profiles: repo,
      cities: cities,
      discovery: FakeDiscoverySettingsRepository(
        settings: const DiscoverySettings(hasLocation: true, lookingFor: 'serious'),
      ),
    );
    await _tapText(tester, 'Edit profile');
    expect(find.byType(EditProfileScreen), findsOneWidget);
    return repo;
  }

  Finder field(String key) => find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(EditableText));

  bool selected(WidgetTester tester, String chip) =>
      tester.widget<DdStickerChip>(find.ancestor(of: find.text(chip), matching: find.byType(DdStickerChip))).selected;

  testWidgets('Me shows the bio and an Edit profile button', (tester) async {
    await pumpRouted(
      tester,
      location: Routes.me,
      profiles: FakeProfileRepository(profile: _me),
    );
    expect(find.text('Mini golf champion'), findsOneWidget);
    expect(find.text('Edit profile'), findsOneWidget);
  });

  testWidgets('opens with my current answers filled in, custom labels included', (tester) async {
    await openEdit(tester);
    expect(find.bySemanticsLabel('Edit profile'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Kat'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Mini golf champion'), findsOneWidget);
    expect(find.text('xe/xem'), findsOneWidget);
    expect(find.text('genderfluid'), findsOneWidget);
    expect(find.text('25–35'), findsOneWidget);
    expect(selected(tester, 'she/her'), isTrue);
    expect(selected(tester, 'he/him'), isFalse);
    expect(find.text('5′ 8″'), findsOneWidget);
    expect(find.text('173 cm'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Austin, TX'), findsOneWidget);
    expect(selected(tester, 'Socially'), isTrue);
    expect(selected(tester, 'Karaoke'), isTrue);
    expect(find.text('Juggling'), findsOneWidget);
  });

  testWidgets('has no birthday field, because the birthday cannot change', (tester) async {
    await openEdit(tester);
    expect(find.text('Birthday'), findsNothing);
    expect(find.byKey(const ValueKey('birthMonth')), findsNothing);
  });

  testWidgets('saving sends only the edit, then goes back to Me with the new answers', (tester) async {
    final repo = await openEdit(tester);
    await tester.enterText(field('firstName'), ' Katherine ');
    await tester.enterText(field('bio'), '   ');
    await _tapText(tester, 'Women');
    await _tapText(tester, 'Save changes');

    expect(repo.saved, isEmpty, reason: 'the profile is not set up again');
    final edit = repo.edits.single;
    expect(edit.firstName.trim(), 'Katherine');
    expect(edit.bio.trim(), isEmpty);
    expect(edit.coordinates, isNull, reason: 'the city did not change');
    expect(edit.lookingFor, 'serious');
    expect(edit.pronouns, ['she/her', 'xe/xem']);
    expect(edit.genderIdentity, [GenderKeys.woman, 'genderfluid']);
    expect(edit.interestedIn, unorderedEquals([GenderKeys.woman, GenderKeys.man]));
    expect((edit.ageMin, edit.ageMax), (25, 35));

    expect(find.byType(EditProfileScreen), findsNothing);
    expect(find.text('Profile saved'), findsOneWidget);
    expect(find.text('Katherine'), findsOneWidget);
  });

  testWidgets('a new city is looked up and moves my location', (tester) async {
    final cities = FakeCityLookup();
    final repo = await openEdit(
      tester,
      profiles: FakeProfileRepository(profile: _me.copyWith(city: 'Dallas, TX')),
      cities: cities,
    );
    await tester.ensureVisible(field('city'));
    await tester.enterText(field('city'), 'austin');
    await _tapText(tester, 'Save changes');
    expect(cities.searched, ['austin']);
    final edit = repo.edits.single;
    expect((edit.city, edit.coordinates), (FakeCityLookup.place.name, FakeCityLookup.place.coordinates));
  });

  testWidgets('someone who signed up before the new questions is asked for them', (tester) async {
    final repo = await openEdit(tester, profiles: FakeProfileRepository(profile: _me.copyWith(heightCm: null)));
    expect(find.text('Not set yet'), findsOneWidget);
    await _tapText(tester, 'Save changes');
    expect(find.text('Pick your height.'), findsOneWidget);
    expect(repo.edits, isEmpty);
  });

  testWidgets('a blank name shows the name error and sends nothing', (tester) async {
    final repo = await openEdit(tester);
    await tester.enterText(field('firstName'), '  ');
    await _tapText(tester, 'Save changes');
    expect(find.text('Enter your first name (up to 40 characters).'), findsOneWidget);
    expect(repo.edits, isEmpty);
  });

  testWidgets('shows a spinner while saving', (tester) async {
    final repo = FakeProfileRepository(profile: _me);
    await openEdit(tester, profiles: repo);
    repo.saveGate = Completer<void>();
    await tester.ensureVisible(find.text('Save changes'));
    await tester.tap(find.text('Save changes'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    repo.saveGate?.complete();
    await tester.pumpAndSettle();
    expect(find.byType(EditProfileScreen), findsNothing);
  });

  testWidgets('a bio the server refuses shows the bio error and stays on the screen', (tester) async {
    final repo = await openEdit(tester);
    repo.saveFailure = const ValidationFailure(ProfileField.bio);
    await _tapText(tester, 'Save changes');
    expect(find.text('Keep your bio to 300 characters or fewer.'), findsOneWidget);
    expect(find.byType(EditProfileScreen), findsOneWidget);
  });

  testWidgets('a refused word shows a friendly message and keeps what was typed', (tester) async {
    const messages = {
      ProfileField.bio: "That has a word we don't allow. Try saying it another way.",
      ProfileField.labels: "One of your pronouns or identity labels has a word we don't allow. Try another one.",
    };
    final repo = await openEdit(tester);
    await tester.enterText(field('firstName'), 'Katie');
    for (final MapEntry(key: field, value: message) in messages.entries) {
      repo.saveFailure = ValidationFailure(field, wordNotAllowed: true);
      await _tapText(tester, 'Save changes');
      expect(find.text(message), findsOneWidget, reason: field.name);
    }
    expect(find.widgetWithText(TextField, 'Katie'), findsOneWidget);
  });

  testWidgets('too many edits in a day shows the limit message', (tester) async {
    final repo = await openEdit(tester);
    repo.saveFailure = const TooManyRequestsFailure();
    await _tapText(tester, 'Save changes');
    expect(find.byType(EditProfileScreen), findsOneWidget);
    expect(find.text('Too many tries. Wait a minute, then try again.'), findsOneWidget);
  });

  testWidgets('if the profile fails to load, shows an error with a retry', (tester) async {
    // On its own, because the router reacts to a failed profile load before any screen does.
    final repo = FakeProfileRepository(profile: _me)..fetchFailure = const NetworkFailure();
    await pumpScreen(
      tester,
      const EditProfileScreen(),
      auth: FakeAuthRepository(signedInAs: FakeAuthRepository.userIdForEmail),
      profiles: repo,
    );
    expect(find.text("We couldn't reach Double Dat. Check your connection and try again."), findsOneWidget);

    repo.fetchFailure = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'Kat'), findsOneWidget);
  });
}
