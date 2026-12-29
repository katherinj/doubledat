import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/core/router/routes.dart';
import 'package:double_dat/features/account/data/account_repository.dart';
import 'package:double_dat/features/account/data/export_sharer.dart';
import 'package:double_dat/features/account/domain/deletion_reason.dart';
import 'package:double_dat/features/account/presentation/delete_account_screen.dart';
import 'package:double_dat/features/welcome/presentation/welcome_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/pump_routed.dart';

Finder get _word => find.byKey(const ValueKey('deleteWord'));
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
      expect(fakes.auth.sentCodesTo, isEmpty);
      expect(fakes.account.deletions, 0);
    });
  });

  group('Delete my account (D14)', () {
    bool canDelete(WidgetTester tester) => tester.widget<OutlinedButton>(_deleteButton).enabled;

    testWidgets('the delete button works only after typing delete, in any capitals', (tester) async {
      final fakes = await pumpRouted(tester, location: Routes.deleteAccount);
      expect(canDelete(tester), isFalse);
      await tester.enterText(_word, 'delet');
      await tester.pump();
      expect(canDelete(tester), isFalse);
      await tester.enterText(_word, ' DELETE ');
      await tester.pump();
      expect(canDelete(tester), isTrue);
      expect(fakes.auth.sentCodesTo, isEmpty);
      expect(fakes.account.deletions, 0);
    });

    testWidgets('typing delete deletes the account without a code or a reason, and signs out', (tester) async {
      holdStill(tester); // It ends on Welcome, whose sparkles never settle.
      final fakes = await pumpRouted(tester, location: Routes.deleteAccount);
      await tester.enterText(_word, 'delete');
      await _tap(tester, _deleteButton);

      expect(fakes.account.deletions, 1);
      expect(fakes.account.feedback, (null, ''));
      expect(fakes.photos.folderWipes, 1, reason: 'my photo files are deleted too');
      expect(fakes.auth.currentUserId, isNull);
      expect(find.byType(WelcomeScreen), findsOneWidget);
    });

    testWidgets('the reason and comment are sent with the deletion', (tester) async {
      holdStill(tester);
      final fakes = await pumpRouted(tester, location: Routes.deleteAccount);
      await _tap(tester, find.text('Taking a break'));
      await _tap(tester, find.text('I met someone'));
      await tester.enterText(find.byKey(const ValueKey('deleteComment')), ' On a double date! ');
      await tester.enterText(_word, 'delete');
      await _tap(tester, _deleteButton);
      expect(fakes.account.feedback, (DeletionReason.metSomeone, 'On a double date!'));
    });

    testWidgets('tapping the picked reason again clears it', (tester) async {
      holdStill(tester);
      final fakes = await pumpRouted(tester, location: Routes.deleteAccount);
      await _tap(tester, find.text('Something else'));
      await _tap(tester, find.text('Something else'));
      await tester.enterText(_word, 'delete');
      await _tap(tester, _deleteButton);
      expect(fakes.account.feedback, (null, ''));
    });

    testWidgets('a failure deleting photo files still finishes the deletion and signs out', (tester) async {
      holdStill(tester); // It ends on Welcome, whose sparkles never settle.
      final photos = FakePhotosRepository()..nextFailure = const NetworkFailure();
      final fakes = await pumpRouted(tester, location: Routes.deleteAccount, photos: photos);
      await tester.enterText(_word, 'delete');
      await _tap(tester, _deleteButton);

      expect(fakes.account.deletions, 1);
      expect(fakes.auth.currentUserId, isNull);
      expect(find.byType(WelcomeScreen), findsOneWidget);
    });

    testWidgets('after a dropped connection the account stays, and trying again deletes it', (tester) async {
      holdStill(tester); // It ends on Welcome, whose sparkles never settle.
      final account = FakeAccountRepository()..nextFailure = const NetworkFailure();
      final fakes = await pumpRouted(tester, location: Routes.deleteAccount, account: account);
      await tester.enterText(_word, 'delete');
      await _tap(tester, _deleteButton);
      expect(account.deletions, 0);
      expect(fakes.auth.currentUserId, isNotNull);

      await _tap(tester, _deleteButton);
      expect(account.deletions, 1);
      expect(fakes.auth.currentUserId, isNull);
    });

    testWidgets('the delete button shows above the keyboard while typing', (tester) async {
      await pumpRouted(tester, location: Routes.deleteAccount);
      final ratio = tester.view.devicePixelRatio;
      final keyboardTop = tester.view.physicalSize.height / ratio - 300;
      tester.view.viewInsets = FakeViewPadding(bottom: 300 * ratio);
      addTearDown(tester.view.resetViewInsets);
      await tester.ensureVisible(_word);
      await tester.tap(_word);
      await tester.enterText(_word, 'delete');
      await tester.pumpAndSettle();

      expect(tester.getRect(_deleteButton).bottom, lessThanOrEqualTo(keyboardTop));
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
    });
  });

  group('Account logic', () {
    test('server refusals become typed failures', () {
      Failure map(String code, String message) => mapAccountException(PostgrestException(message: message, code: code));

      expect(map('42501', 'complete your profile first'), isA<NotSignedInFailure>());
      expect((map('54000', 'too many exports today') as AccountFailure).problem, AccountProblem.dailyExportLimit);
      expect(map('XX000', 'boom'), isA<UnknownFailure>());
    });

    test('the export file is named with the date', () {
      expect(exportFileName(DateTime(2026, 3, 7)), 'double-dat-data-2026-03-07.json');
    });
  });
}
