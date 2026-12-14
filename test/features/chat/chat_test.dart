import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/core/router/routes.dart';
import 'package:double_dat/core/telemetry/analytics.dart';
import 'package:double_dat/core/theme/dd_colors.dart';
import 'package:double_dat/features/chat/data/chat_repository.dart';
import 'package:double_dat/features/chat/domain/chat.dart';
import 'package:double_dat/features/chat/presentation/chat_controller.dart';
import 'package:double_dat/features/chat/presentation/chat_screen.dart';
import 'package:double_dat/features/chat/presentation/widgets/chat_items.dart';
import 'package:double_dat/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_routed.dart';
import '../matching/matching_fixtures.dart';

const _matchId = 'match-1';
var _id = 0;

ChatMessage msg(String senderId, String body, {int? id}) =>
    ChatMessage(id: id ?? ++_id, matchId: _matchId, senderId: senderId, body: body, createdAt: DateTime(2026, 12, 14));

Future<FakeChatRepository> pumpChat(
  WidgetTester tester, {
  FakeChatRepository? chat,
  FakeMatchingRepository? matching,
}) async {
  final fakes = await pumpRouted(
    tester,
    location: Routes.chatFor(_matchId),
    duos: FakeDuosRepository(duos: [tacoTwins]),
    matching: matching ?? FakeMatchingRepository(matches: [tacoMatch()]),
    chat: chat,
  );
  return fakes.chat;
}

Future<void> sendText(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump();
  await tester.tap(find.bySemanticsLabel('Send'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => _id = 0);

  group('Group chat', () {
    testWidgets('a new chat shows the four people, the mixed color and an icebreaker', (tester) async {
      await pumpChat(tester);
      expect(find.text('Jess & Priya'), findsOneWidget);
      expect(find.text('Kat, Maya, Jess & Priya'), findsOneWidget);
      expect(find.text('= your chat color, Cotton candy'), findsOneWidget);
      expect(find.text('ICEBREAKER'), findsOneWidget);
      final background = tester.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor;
      expect(background, DdAppColors.byKey('cotton_candy').tint);
    });

    testWidgets("the icebreaker's dashed border is drawn over its white card, not hidden behind it", (tester) async {
      await pumpChat(tester);
      final paint = tester.widget<CustomPaint>(
        find.descendant(of: find.byType(IcebreakerCard), matching: find.byType(CustomPaint)).first,
      );
      expect(paint.foregroundPainter, isNotNull);
      expect(paint.painter, isNull);
    });

    testWidgets("my duo's messages sit on the right in our color, theirs on the left in theirs", (tester) async {
      await pumpChat(
        tester,
        chat: FakeChatRepository(
          messages: {
            _matchId: [msg('jess', 'Love that you two are trivia people'), msg('friend-1', 'Taco trivia Saturday?')],
          },
        ),
      );
      Align alignOf(String body) =>
          tester.widget<Align>(find.ancestor(of: find.text(body), matching: find.byType(Align)).first);
      Color? colorOf(String body) =>
          (tester
                      .widget<Container>(find.ancestor(of: find.text(body), matching: find.byType(Container)).first)
                      .decoration
                  as BoxDecoration?)
              ?.color;

      expect(alignOf('Love that you two are trivia people').alignment, Alignment.centerLeft);
      expect(colorOf('Love that you two are trivia people'), DdAppColors.byKey('blue').color);
      expect(alignOf('Taco trivia Saturday?').alignment, Alignment.centerRight);
      expect(colorOf('Taco trivia Saturday?'), DdAppColors.byKey('pink').color);
      expect(find.text('Jess'), findsOneWidget);
      expect(find.text('Maya'), findsOneWidget);
      expect(find.bySemanticsLabel('Jess: Love that you two are trivia people'), findsOneWidget);
    });

    testWidgets('sending shows my message once and clears the box', (tester) async {
      final chat = await pumpChat(tester);
      await sendText(tester, '  We are so in  ');
      expect(chat.sent.single, (matchId: _matchId, body: 'We are so in'));
      expect(trackedEvents(tester), [AnalyticsEvent.messageSent]);
      expect(find.text('We are so in'), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).controller?.text, isEmpty);
    });

    testWidgets('the send button does nothing until there is something to send', (tester) async {
      final chat = await pumpChat(tester);
      await tester.enterText(find.byType(TextField), '   ');
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Send'));
      await tester.pumpAndSettle();
      expect(chat.sent, isEmpty);
    });

    testWidgets('a refused message is explained and stays in the box', (tester) async {
      final chat = await pumpChat(tester);
      chat.nextSendFailure = const ChatFailure(ChatProblem.slowDown);
      await sendText(tester, 'one more');
      expect(find.text("That's a lot of messages at once. Try again in a minute."), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).controller?.text, 'one more');
    });

    testWidgets('a message from the other duo appears as it arrives and counts as read', (tester) async {
      final chat = await pumpChat(tester);
      chat.receive(msg('priya', 'Saturday works!', id: 77));
      await tester.pumpAndSettle();
      expect(find.text('Saturday works!'), findsOneWidget);
      expect(chat.readUpTo[_matchId], 77);
    });

    testWidgets('opening the chat marks everything read', (tester) async {
      final chat = await pumpChat(
        tester,
        chat: FakeChatRepository(
          messages: {
            _matchId: [msg('jess', 'hi', id: 5), msg('priya', 'hey', id: 9)],
          },
        ),
      );
      expect(chat.readUpTo[_matchId], 9);
    });

    testWidgets('older messages load when scrolling up, then the start of the chat shows', (tester) async {
      await pumpChat(
        tester,
        chat: FakeChatRepository(
          messages: {
            _matchId: [for (var i = 1; i <= 60; i++) msg(i.isEven ? 'jess' : 'friend-1', 'Message $i', id: i)],
          },
        ),
      );
      expect(find.text('Message 60'), findsOneWidget);
      expect(find.text('ICEBREAKER'), findsNothing);
      for (var i = 0; i < 20 && find.text('ICEBREAKER').evaluate().isEmpty; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, 600));
        await tester.pumpAndSettle();
      }
      expect(find.text('Message 1'), findsOneWidget);
      expect(find.text('ICEBREAKER'), findsOneWidget);
    });

    testWidgets("a message from someone who's no longer in the chat says Deleted user", (tester) async {
      await pumpChat(
        tester,
        chat: FakeChatRepository(
          messages: {
            _matchId: [msg('gone', 'old message')],
          },
        ),
      );
      expect(find.text('Deleted user'), findsOneWidget);
    });

    testWidgets('a network error is friendly and can be retried', (tester) async {
      final chat = FakeChatRepository()..fetchFailure = const NetworkFailure();
      await pumpChat(tester, chat: chat);
      expect(find.text("We couldn't reach Double Dat. Check your connection and try again."), findsOneWidget);
      chat
        ..fetchFailure = null
        ..messages[_matchId] = [msg('jess', 'back again')];
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('back again'), findsOneWidget);
    });

    testWidgets('a match that ended or was never mine says so', (tester) async {
      await pumpChat(tester, matching: FakeMatchingRepository());
      expect(find.text("This match isn't available anymore."), findsOneWidget);
      await pumpChat(tester, chat: FakeChatRepository()..fetchFailure = const ChatFailure(ChatProblem.matchGone));
      expect(find.text("This match isn't available anymore."), findsOneWidget);
    });

    testWidgets('back returns to where the chat was opened from', (tester) async {
      await pumpRouted(
        tester,
        location: Routes.inbox,
        duos: FakeDuosRepository(duos: [tacoTwins]),
        matching: FakeMatchingRepository(matches: [tacoMatch()]),
      );
      await tester.tap(find.text('Jess & Priya'));
      await tester.pumpAndSettle();
      expect(find.byType(ChatScreen), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(ChatScreen), findsNothing);
      expect(find.text('Inbox'), findsWidgets);
    });

    testWidgets('fits at 200% text size', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpChat(
        tester,
        chat: FakeChatRepository(
          messages: {
            _matchId: [msg('jess', 'A longer message to wrap over several lines')],
          },
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('Inbox chat rows', () {
    Future<void> pumpInbox(WidgetTester tester, List<ChatSummary> chats) => pumpRouted(
      tester,
      location: Routes.inbox,
      duos: FakeDuosRepository(duos: [tacoTwins]),
      matching: FakeMatchingRepository(matches: [tacoMatch()]),
      chat: FakeChatRepository(chats: chats),
    );

    testWidgets('show the newest message and an unread dot', (tester) async {
      await pumpInbox(tester, [
        ChatSummary(
          matchId: _matchId,
          lastMessageId: 9,
          lastSenderId: 'jess',
          lastBody: 'Saturday?',
          lastAt: DateTime.now(),
          unreadCount: 2,
        ),
      ]);
      expect(find.text('Jess: Saturday?'), findsOneWidget);
      // The dot is read as part of the row, so the row announces it.
      expect(find.bySemanticsLabel(RegExp('2 unread messages')), findsOneWidget);
    });

    testWidgets('a match nobody has written in yet invites a first message', (tester) async {
      await pumpInbox(tester, [const ChatSummary(matchId: _matchId)]);
      expect(find.text('New match. Say hi!'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('unread')), findsNothing);
    });

    testWidgets('my own last message shows my name', (tester) async {
      await pumpInbox(tester, [
        ChatSummary(
          matchId: _matchId,
          lastMessageId: 3,
          lastSenderId: kat.id,
          lastBody: 'See you there',
          lastAt: DateTime.now(),
        ),
      ]);
      expect(find.text('Kat: See you there'), findsOneWidget);
    });
  });

  group('chat logic', () {
    test('merging never shows a message twice and keeps send order', () {
      final merged = mergeMessages(
        [msg('a', 'one', id: 1), msg('b', 'three', id: 3)],
        [msg('c', 'two', id: 2), msg('b', 'three', id: 3)],
      );
      expect(merged.map((m) => m.id), [1, 2, 3]);
    });

    test('everyone in a chat gets the same icebreaker', () {
      final l10n = AppLocalizationsEn();
      expect(icebreakerFor(l10n, 'abc'), icebreakerFor(l10n, 'abc'));
      expect(
        {for (var i = 0; i < 30; i++) icebreakerFor(l10n, 'match-$i')}.length,
        greaterThan(1),
        reason: 'different chats get different prompts',
      );
    });

    test('a Realtime or send_message row becomes a message', () {
      final message = ChatMessage.fromJson({
        'id': 42,
        'match_id': 'm',
        'sender_id': 's',
        'body': 'hi',
        'created_at': '2026-12-14T18:00:00.000Z',
        'deleted_at': null,
      });
      expect(message.id, 42);
      expect(message.createdAt, DateTime.utc(2026, 12, 14, 18));
    });

    test('chat errors map to friendly failures', () {
      Failure map(String code, String message) => mapChatException(PostgrestException(message: message, code: code));
      expect((map('42501', 'match not found') as ChatFailure).problem, ChatProblem.matchGone);
      expect((map('22023', 'message must be 1 to 2000 characters') as ChatFailure).problem, ChatProblem.invalidMessage);
      expect((map('54000', 'too many messages, try again in a minute') as ChatFailure).problem, ChatProblem.slowDown);
      expect(map('42501', 'not signed in'), isA<NotSignedInFailure>());
      expect(map('XX000', 'boom'), isA<UnknownFailure>());
    });
  });

  testWidgets('ColorPill reads its color name to screen readers', (tester) async {
    await pumpChat(tester);
    expect(find.byType(ColorPill), findsOneWidget);
    expect(find.bySemanticsLabel('Your chat color is Cotton candy'), findsOneWidget);
  });
}
