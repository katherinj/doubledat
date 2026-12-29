import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/core/router/routes.dart';
import 'package:double_dat/features/account/data/account_repository.dart';
import 'package:double_dat/features/account/data/export_sharer.dart';
import 'package:double_dat/features/account/presentation/delete_account_screen.dart';
import 'package:double_dat/features/welcome/presentation/welcome_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/pump_routed.dart';

Finder get _codeField => find.byKey(const ValueKey('deleteCode'));
Finder get _sendCode => find.widgetWithText(OutlinedButton, 'Email me a code');
Finder get _deleteButton => find.widgetWithText(OutlinedButton, 'Delete my account');

/// Scrolls to [finder] first: on a short test screen, or at large text, the bottom of the page starts out of view
/// (and a lazy list has not built it yet).
Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    final list = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(finder, 200, scrollable: list);
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('Account rows on Me', () {
    testWidgets('Me offers Download my data and Delete my account', (tester) async {
      await pumpRouted(tester, location: Routes.me);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
      await tester.pumpAndSettle();

      expect(find.text('Download my data'), findsOneWidget);
      expect(find.text('Delete my account'), findsOneWidget);
    });

    testWidgets('download my data exports and hands the file to the share sheet', (tester) async {
      final account = FakeAccountRepository()..exportJson = '{"profile": {"first_name": "Kat"}}';
      final fakes = await pumpRouted(tester, location: Routes.me, account: account);

      await _tap(tester, find.text('Download my data'));

      expect(account.exports, 1);
      expect(fakes.sharer.shared, ['{"profile": {"first_name": "Kat"}}']);
    });

    testWidgets('a refused download shows a friendly message and shares nothing', (tester) async {
      final account = FakeAccountRepository()..nextFailure = const AccountFailure(AccountProblem.dailyExportLimit);
      final fakes = await pumpRouted(tester, location: Routes.me, account: account);

      await _tap(tester, find.text('Download my data'));

      expect(find.text('You can download your data 3 times a day. Try again tomorrow.'), findsOneWidget);
      expect(fakes.sharer.shared, isEmpty);
    });

    testWidgets('delete my account explains what happens before anything is sent', (tester) async {
      final fakes = await pumpRouted(tester, location: Routes.me);

      await _tap(tester, find.text('Delete my account'));

      expect(find.text('Delete your account?'), findsOneWidget);
      expect(find.text('Your friends keep the colors you unlocked together.'), findsOneWidget);
      expect(find.text("To make sure it's you, we'll send a code to kat@example.test."), findsOneWidget);
      expect(fakes.auth.sentCodesTo, isEmpty);
      expect(fakes.account.deletions, 0);
    });
  });

  group('Delete my account (D14)', () {
    Future<void> toCodeStep(WidgetTester tester) async {
      await _tap(tester, _sendCode);
      expect(find.text('Enter your code'), findsOneWidget);
    }

    testWidgets('emailing a code sends it to the signed-in address and asks for it', (tester) async {
      final fakes = await pumpRouted(tester, location: Routes.deleteAccount);

      await toCodeStep(tester);

      expect(fakes.auth.sentCodesTo, ['kat@example.test']);
      expect(find.text('We sent a 6-digit code to kat@example.test.'), findsOneWidget);
    });

    testWidgets('the right code deletes the account and signs out to Welcome', (tester) async {
      holdStill(tester); // It ends on Welcome, whose sparkles never settle.
      final fakes = await pumpRouted(tester, location: Routes.deleteAccount);
      await toCodeStep(tester);

      await tester.enterText(_codeField, FakeAuthRepository.validCode);
      await _tap(tester, _deleteButton);

      expect(fakes.account.deletions, 1);
      expect(fakes.photos.folderWipes, 1, reason: 'my photo files are deleted too');
      expect(fakes.auth.currentUserId, isNull);
      expect(find.byType(WelcomeScreen), findsOneWidget);
    });

    testWidgets('a failure deleting photo files still finishes the deletion and signs out', (tester) async {
      holdStill(tester); // It ends on Welcome, whose sparkles never settle.
      final photos = FakePhotosRepository()..nextFailure = const NetworkFailure();
      final fakes = await pumpRouted(tester, location: Routes.deleteAccount, photos: photos);
      await toCodeStep(tester);

      await tester.enterText(_codeField, FakeAuthRepository.validCode);
      await _tap(tester, _deleteButton);

      expect(fakes.account.deletions, 1);
      expect(fakes.auth.currentUserId, isNull);
      expect(find.byType(WelcomeScreen), findsOneWidget);
    });

    testWidgets('a wrong code is refused and nothing is deleted', (tester) async {
      final fakes = await pumpRouted(tester, location: Routes.deleteAccount);
      await toCodeStep(tester);

      await tester.enterText(_codeField, '111111');
      await _tap(tester, _deleteButton);

      expect(fakes.account.deletions, 0);
      expect(find.byType(DeleteAccountScreen), findsOneWidget);
      expect(fakes.auth.currentUserId, isNotNull);
    });

    testWidgets('a code that is too short is refused without asking the server', (tester) async {
      final fakes = await pumpRouted(tester, location: Routes.deleteAccount);
      await toCodeStep(tester);

      await tester.enterText(_codeField, '123');
      await _tap(tester, _deleteButton);

      expect(fakes.auth.verified, isEmpty);
      expect(fakes.account.deletions, 0);
    });

    testWidgets('a sign-in that is too old asks for a new code, which can then be sent', (tester) async {
      final account = FakeAccountRepository()..nextFailure = const AccountFailure(AccountProblem.reauthRequired);
      final fakes = await pumpRouted(tester, location: Routes.deleteAccount, account: account);
      await toCodeStep(tester);

      await tester.enterText(_codeField, FakeAuthRepository.validCode);
      await _tap(tester, _deleteButton);

      expect(find.text('That code is too old now. Send a new one to finish.'), findsOneWidget);
      expect(account.deletions, 0);

      await _tap(tester, find.text('Send a new code'));

      expect(fakes.auth.sentCodesTo, hasLength(2));
      expect(find.text('We sent a new code.'), findsOneWidget);
    });

    testWidgets('after a dropped connection, trying again deletes without a new code', (tester) async {
      holdStill(tester); // It ends on Welcome, whose sparkles never settle.
      final account = FakeAccountRepository()..nextFailure = const NetworkFailure();
      final fakes = await pumpRouted(tester, location: Routes.deleteAccount, account: account);
      await toCodeStep(tester);
      await tester.enterText(_codeField, FakeAuthRepository.validCode);

      await _tap(tester, _deleteButton);
      expect(account.deletions, 0);

      await _tap(tester, _deleteButton);

      expect(account.deletions, 1);
      expect(fakes.auth.verified, hasLength(1));
    });

    testWidgets('Keep my account goes back to Me without deleting', (tester) async {
      final fakes = await pumpRouted(tester, location: Routes.me);
      await _tap(tester, find.text('Delete my account'));

      await _tap(tester, find.text('Keep my account'));

      expect(find.byType(DeleteAccountScreen), findsNothing);
      expect(find.text('Download my data'), findsOneWidget);
      expect(fakes.account.deletions, 0);
    });

    testWidgets('the delete screen works at 200% text size', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpRouted(tester, location: Routes.deleteAccount);

      expect(tester.takeException(), isNull);
      await toCodeStep(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('Account logic', () {
    test('server refusals become typed failures', () {
      Failure map(String code, String message) => mapAccountException(PostgrestException(message: message, code: code));

      expect(map('42501', 'recent sign-in required'), isA<AccountFailure>());
      expect((map('42501', 'recent sign-in required') as AccountFailure).problem, AccountProblem.reauthRequired);
      expect(map('42501', 'complete your profile first'), isA<NotSignedInFailure>());
      expect((map('54000', 'too many exports today') as AccountFailure).problem, AccountProblem.dailyExportLimit);
      expect(map('XX000', 'boom'), isA<UnknownFailure>());
    });

    test('the export file is named with the date', () {
      expect(exportFileName(DateTime(2026, 3, 7)), 'double-dat-data-2026-03-07.json');
    });
  });
}
