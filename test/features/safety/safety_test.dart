import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/core/router/routes.dart';
import 'package:double_dat/features/chat/domain/chat.dart';
import 'package:double_dat/features/chat/presentation/chat_screen.dart';
import 'package:double_dat/features/matching/presentation/inbox_screen.dart';
import 'package:double_dat/features/safety/data/safety_repository.dart';
import 'package:double_dat/features/safety/domain/safety.dart';
import 'package:double_dat/features/safety/presentation/report_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_routed.dart';
import '../matching/matching_fixtures.dart';

ChatMessage _msg(int id, String senderId, String body) =>
    ChatMessage(id: id, matchId: 'match-1', senderId: senderId, body: body, createdAt: DateTime(2026, 12, 15));

Finder get _sendReport => find.widgetWithText(OutlinedButton, 'Send report');

/// Scrolls the sheet to [finder] first: on a short test screen the bottom of the sheet starts out of view.
Future<void> _tapInSheet(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  Future<FakeSafetyRepository> pumpDiscover(WidgetTester tester, {FakeSafetyRepository? safety}) async {
    final matching = FakeMatchingRepository(
      cards: {
        tacoTwins.duo.id: [jessAndPriya, rioAndNoor],
      },
    );
    final fakes = await pumpRouted(
      tester,
      location: Routes.discover,
      duos: FakeDuosRepository(duos: [tacoTwins]),
      matching: matching,
      safety: safety,
    );
    return fakes.safety;
  }

  Future<FakeSafetyRepository> pumpChat(WidgetTester tester, {List<ChatMessage> messages = const []}) async {
    final fakes = await pumpRouted(
      tester,
      location: Routes.chatFor('match-1'),
      duos: FakeDuosRepository(duos: [tacoTwins]),
      matching: FakeMatchingRepository(matches: [tacoMatch()]),
      chat: FakeChatRepository(messages: {'match-1': messages}),
    );
    return fakes.safety;
  }

  Future<void> openCardReport(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('More options'));
    await tester.pumpAndSettle();
  }

  group('Report or block (D12) from Discover', () {
    testWidgets('a reason must be picked before the report can be sent', (tester) async {
      await pumpDiscover(tester);
      await openCardReport(tester);

      expect(find.text('Report Jess & Priya'), findsOneWidget);
      expect(find.text("They won't know you reported them. Our team reviews every report within 24 hours."), findsOne);
      expect(tester.widget<OutlinedButton>(_sendReport).onPressed, isNull);

      await tester.tap(find.text('Fake profile'));
      await tester.pump();
      expect(tester.widget<OutlinedButton>(_sendReport).onPressed, isNotNull);
    });

    testWidgets('sends the reason with the block on by default, thanks you, and takes the card away', (tester) async {
      final safety = await pumpDiscover(tester);
      await openCardReport(tester);
      await tester.tap(find.text('Harassment or hate'));
      await tester.pump();
      await _tapInSheet(tester, _sendReport);

      expect(find.text('Thanks for telling us'), findsOneWidget);
      expect(find.textContaining("You've blocked them"), findsOneWidget);
      expect(safety.reports.single.reason, ReportReason.harassment);
      expect(safety.reports.single.block, isTrue);
      expect((safety.reports.single.target as DuoReport).duoId, jessAndPriya.duoId);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Sunday Funday'), findsOneWidget);
      expect(find.text('Jess & Priya'), findsNothing);
    });

    testWidgets('with the block turned off, only the report is sent', (tester) async {
      final safety = await pumpDiscover(tester);
      await openCardReport(tester);
      await tester.tap(find.text('Something else'));
      await _tapInSheet(tester, find.byType(Switch));
      await _tapInSheet(tester, _sendReport);

      expect(safety.reports.single.block, isFalse);
      expect(find.textContaining("We'll review it within 24 hours."), findsOneWidget);
    });

    testWidgets('a refused report keeps the sheet open with a friendly message', (tester) async {
      final safety = FakeSafetyRepository()..nextFailure = const SafetyFailure(SafetyProblem.dailyLimit);
      await pumpDiscover(tester, safety: safety);
      await openCardReport(tester);
      await tester.tap(find.text('Safety concern'));
      await tester.pump();
      await _tapInSheet(tester, _sendReport);

      expect(find.textContaining("You've sent a lot of reports today."), findsOneWidget);
      expect(find.text('Report Jess & Priya'), findsOneWidget);
      expect(safety.reports, isEmpty);

      await _tapInSheet(tester, _sendReport);
      expect(find.text('Thanks for telling us'), findsOneWidget);
    });

    testWidgets('cancel closes the sheet and keeps the card', (tester) async {
      final safety = await pumpDiscover(tester);
      await openCardReport(tester);
      await _tapInSheet(tester, find.text('Cancel'));

      expect(find.text('Report Jess & Priya'), findsNothing);
      expect(find.text('Jess & Priya'), findsOneWidget);
      expect(safety.reports, isEmpty);
    });

    testWidgets('reasons are a single-choice list for screen readers', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpDiscover(tester);
      await openCardReport(tester);
      await tester.tap(find.text('Inappropriate content'));
      await tester.pump();

      expect(
        tester.getSemantics(find.bySemanticsLabel('Inappropriate content')),
        isSemantics(isInMutuallyExclusiveGroup: true, hasCheckedState: true, isChecked: true, hasTapAction: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Fake profile')),
        isSemantics(hasCheckedState: true, isChecked: false),
      );
      semantics.dispose();
    });

    testWidgets("the card's more button is its own control for screen readers", (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpDiscover(tester);
      expect(
        tester.getSemantics(find.bySemanticsLabel('More options')),
        isSemantics(label: 'More options', isButton: true, hasTapAction: true),
      );
      semantics.dispose();
    });

    testWidgets('the sheet fits at 200% text size', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpDiscover(tester);
      await openCardReport(tester);
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(_sendReport, 200, scrollable: find.byType(Scrollable).last);
      expect(_sendReport, findsOneWidget);
    });
  });

  group('Chat safety', () {
    Future<void> openMenu(WidgetTester tester) async {
      await tester.tap(find.bySemanticsLabel('More options'));
      await tester.pumpAndSettle();
    }

    testWidgets('the chat menu offers report or block, and unmatch', (tester) async {
      await pumpChat(tester);
      await openMenu(tester);
      expect(find.text('Report or block'), findsOneWidget);
      expect(find.text('Unmatch'), findsOneWidget);
    });

    testWidgets('unmatching asks first, then ends the match and goes to the Inbox', (tester) async {
      final safety = await pumpChat(tester);
      await openMenu(tester);
      await tester.tap(find.text('Unmatch'));
      await tester.pumpAndSettle();

      expect(find.text('Unmatch Jess & Priya?'), findsOneWidget);
      await tester.tap(find.text('Keep it'));
      await tester.pumpAndSettle();
      expect(safety.unmatched, isEmpty);
      expect(find.byType(ChatScreen), findsOneWidget);

      await openMenu(tester);
      await tester.tap(find.text('Unmatch'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Unmatch'));
      await tester.pumpAndSettle();

      expect(safety.unmatched, ['match-1']);
      expect(find.byType(InboxScreen), findsOneWidget);
      expect(find.text('Jess & Priya'), findsNothing);
    });

    testWidgets('reporting and blocking the other duo closes the chat', (tester) async {
      final safety = await pumpChat(tester);
      await openMenu(tester);
      await tester.tap(find.text('Report or block'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Harassment or hate'));
      await tester.pump();
      await _tapInSheet(tester, _sendReport);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect((safety.reports.single.target as DuoReport).duoId, 'karaoke');
      expect(find.byType(InboxScreen), findsOneWidget);
    });

    testWidgets('a report without a block leaves the chat open', (tester) async {
      await pumpChat(tester);
      await openMenu(tester);
      await tester.tap(find.text('Report or block'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fake profile'));
      await _tapInSheet(tester, find.byType(Switch));
      await _tapInSheet(tester, _sendReport);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(find.byType(ChatScreen), findsOneWidget);
    });

    testWidgets("long-pressing their message reports that message; my duo's messages can't be reported", (
      tester,
    ) async {
      final safety = await pumpChat(
        tester,
        messages: [_msg(1, 'jess', 'Something rude'), _msg(2, 'friend-1', 'Our own message')],
      );

      await tester.longPress(find.text('Our own message'));
      await tester.pumpAndSettle();
      expect(find.byType(ReportSheet), findsNothing);

      await tester.longPress(find.text('Something rude'));
      await tester.pumpAndSettle();
      expect(find.text('Report this message'), findsOneWidget);
      expect(find.text('From Jess: "Something rude"'), findsOneWidget);
      expect(find.text('Also block Jess'), findsOneWidget);

      await tester.tap(find.text('Harassment or hate'));
      await _tapInSheet(tester, find.byType(Switch));
      await _tapInSheet(tester, _sendReport);

      final target = safety.reports.single.target as MessageReport;
      expect(target.messageId, 1);
      expect(target.type, 'message');
      expect(target.id, '1');
    });

    testWidgets('a message bubble tells screen readers it can be reported', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpChat(tester, messages: [_msg(1, 'jess', 'Hello there')]);
      expect(tester.getSemantics(find.bySemanticsLabel('Jess: Hello there')), isSemantics(hasLongPressAction: true));
      semantics.dispose();
    });
  });

  group('Leaving a duo', () {
    Future<({FakeSafetyRepository safety, FakeDuosRepository duos})> pumpDuos(
      WidgetTester tester, {
      FakeSafetyRepository? safety,
    }) async {
      final duos = FakeDuosRepository(duos: [tacoTwins, brunchClub]);
      final fakes = await pumpRouted(tester, location: Routes.duos, duos: duos, safety: safety);
      return (safety: fakes.safety, duos: duos);
    }

    Future<void> chooseLeave(WidgetTester tester) async {
      await tester.tap(find.bySemanticsLabel('More options').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Leave duo'));
      await tester.pumpAndSettle();
    }

    testWidgets('asks first, then dissolves the duo and removes its card', (tester) async {
      final fakes = await pumpDuos(tester);
      await chooseLeave(tester);

      expect(find.text('Leave your duo with Maya?'), findsOneWidget);
      expect(find.textContaining('Your colors stay unlocked.'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Leave duo'));
      await tester.pumpAndSettle();

      expect(fakes.safety.left, [tacoTwins.duo.id]);
      expect(find.text('You & Maya'), findsNothing);
      expect(find.text('You & Lou'), findsOneWidget);
    });

    testWidgets('keeping it changes nothing', (tester) async {
      final fakes = await pumpDuos(tester);
      await chooseLeave(tester);
      await tester.tap(find.text('Keep it'));
      await tester.pumpAndSettle();

      expect(fakes.safety.left, isEmpty);
      expect(find.text('You & Maya'), findsOneWidget);
    });

    testWidgets('a refused leave shows a friendly message and keeps the duo', (tester) async {
      final safety = FakeSafetyRepository()..nextFailure = const SafetyFailure(SafetyProblem.notFound);
      await pumpDuos(tester, safety: safety);
      await chooseLeave(tester);
      await tester.tap(find.widgetWithText(TextButton, 'Leave duo'));
      await tester.pumpAndSettle();

      expect(find.textContaining("We couldn't find that anymore."), findsOneWidget);
      expect(find.text('You & Maya'), findsOneWidget);
    });
  });

  group('Safety logic', () {
    test('report reasons use the values the database accepts', () {
      expect(
        [for (final r in ReportReason.values) r.wire],
        ['underage', 'fake_profile', 'harassment', 'inappropriate', 'safety', 'other'],
      );
    });

    test('server refusals become typed failures, never raw errors', () {
      Failure map(String code, String message) => mapSafetyException(PostgrestException(message: message, code: code));

      expect(map('54000', 'too many reports today'), isA<SafetyFailure>());
      expect((map('54000', 'too many reports today') as SafetyFailure).problem, SafetyProblem.dailyLimit);
      expect((map('42501', 'match not found') as SafetyFailure).problem, SafetyProblem.notFound);
      expect((map('42501', 'duo not found') as SafetyFailure).problem, SafetyProblem.notFound);
      expect((map('22023', 'message not found') as SafetyFailure).problem, SafetyProblem.notFound);
      expect((map('22023', 'unknown reason') as SafetyFailure).problem, SafetyProblem.invalidReport);
      expect(map('42501', 'not signed in'), isA<NotSignedInFailure>());
      expect(map('XX000', 'boom'), isA<UnknownFailure>());
    });
  });
}
