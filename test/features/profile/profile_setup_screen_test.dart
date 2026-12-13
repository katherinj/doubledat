import 'dart:async';

import 'package:double_dat/core/errors/failure.dart';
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
  Future<FakeProfileRepository> pump(WidgetTester tester, {FakeProfileRepository? profiles}) async {
    final repo = profiles ?? FakeProfileRepository();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pumpScreen(tester, ProfileSetupScreen(clock: () => _today), profiles: repo);
    return repo;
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
}
