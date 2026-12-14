import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/core/router/routes.dart';
import 'package:double_dat/features/chat/presentation/chat_screen.dart';
import 'package:double_dat/features/matching/presentation/inbox_screen.dart';
import 'package:double_dat/features/notifications/domain/app_notification.dart';
import 'package:double_dat/features/notifications/presentation/notification_text.dart';
import 'package:double_dat/features/notifications/presentation/notifications_screen.dart';
import 'package:double_dat/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/pump_routed.dart';

// 2 PM local on a fixed day, so Today and Earlier never drift.
final _now = DateTime(2026, 12, 14, 14);

AppNotification _n(
  String id,
  NotificationKind kind, {
  required DateTime at,
  bool read = false,
  String? actor,
  String? duoName,
  bool newColor = false,
}) => AppNotification(
  id: id,
  kind: kind,
  duoId: 'duo-a',
  likeId: kind == NotificationKind.likeToVeto || kind == NotificationKind.likeVetoed ? 'like-$id' : null,
  matchId: kind == NotificationKind.match || kind == NotificationKind.message ? 'match-$id' : null,
  data: NotificationData(duoName: duoName, names: const ['Jess', 'Priya'], actor: actor, newColor: newColor),
  createdAt: at,
  readAt: read ? at : null,
);

final _items = [
  _n('m1', NotificationKind.match, at: _now.subtract(const Duration(minutes: 2)), newColor: true),
  _n(
    'l1',
    NotificationKind.likeToVeto,
    at: _now.subtract(const Duration(hours: 3)),
    actor: 'Maya',
    duoName: 'Taco Night',
  ),
  _n('v1', NotificationKind.likeVetoed, at: _now.subtract(const Duration(days: 1)), actor: 'Lou', read: true),
  _n('x1', NotificationKind.message, at: _now),
];

Widget _screen() => NotificationsScreen(clock: () => _now);

void main() {
  group('Notifications (D13)', () {
    testWidgets('rows are grouped into Today and Earlier with what happened and when', (tester) async {
      await pumpScreen(tester, _screen(), notifications: FakeNotificationsRepository(items: List.of(_items)));
      await tester.pumpAndSettle();

      expect(find.text('TODAY'), findsOneWidget);
      expect(find.text('EARLIER'), findsOneWidget);
      expect(find.text("It's a double! You two matched with Jess & Priya, and unlocked a new color."), findsOneWidget);
      expect(find.text('2m ago'), findsOneWidget);
      expect(find.text('Maya liked Taco Night. Veto?'), findsOneWidget);
      expect(find.text('3h ago'), findsOneWidget);
      expect(find.text('Lou vetoed your like for Jess & Priya.'), findsOneWidget);
      expect(find.text('Yesterday'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('EARLIER')).dy,
        greaterThan(tester.getTopLeft(find.text('Maya liked Taco Night. Veto?')).dy),
      );
    });

    testWidgets('chat messages are pushes only and never listed', (tester) async {
      await pumpScreen(tester, _screen(), notifications: FakeNotificationsRepository(items: List.of(_items)));
      await tester.pumpAndSettle();

      expect(find.textContaining('New messages'), findsNothing);
    });

    testWidgets('new rows show a dot, and opening the screen marks everything read once', (tester) async {
      final fake = FakeNotificationsRepository(items: List.of(_items));
      await pumpScreen(tester, _screen(), notifications: fake);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('unreadDot')), findsNWidgets(2));
      expect(find.bySemanticsLabel(RegExp(r'^New, Maya liked')), findsOneWidget);
      expect(fake.markReadCalls, [null]);
    });

    testWidgets('nothing is marked read when everything already is', (tester) async {
      final fake = FakeNotificationsRepository(
        items: [_n('v1', NotificationKind.likeVetoed, at: _now, read: true, actor: 'Lou')],
      );
      await pumpScreen(tester, _screen(), notifications: fake);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('unreadDot')), findsNothing);
      expect(fake.markReadCalls, isEmpty);
    });

    testWidgets('with nothing yet, it says what will show up here', (tester) async {
      await pumpScreen(tester, _screen(), notifications: FakeNotificationsRepository());
      await tester.pumpAndSettle();

      expect(find.text('Nothing new yet'), findsOneWidget);
    });

    testWidgets('a failed load shows a friendly error and can try again', (tester) async {
      final fake = FakeNotificationsRepository(items: List.of(_items))..nextFailure = const NetworkFailure();
      await pumpScreen(tester, _screen(), notifications: fake);
      await tester.pumpAndSettle();

      expect(find.textContaining('connection'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Maya liked Taco Night. Veto?'), findsOneWidget);
    });

    testWidgets('rows fit at 200% text size and keep 44 pt targets', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpScreen(tester, _screen(), notifications: FakeNotificationsRepository(items: List.of(_items)));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final row = tester.getSize(find.bySemanticsLabel(RegExp(r'^New, Maya liked')));
      expect(row.height, greaterThanOrEqualTo(44));
    });
  });

  group('Opening notifications', () {
    testWidgets('the Inbox bell shows a dot for new ones and clears it after a visit', (tester) async {
      final fake = FakeNotificationsRepository(
        items: [_n('l1', NotificationKind.likeToVeto, at: DateTime.now(), actor: 'Maya')],
      );
      await pumpRouted(tester, location: Routes.inbox, notifications: fake);

      expect(find.bySemanticsLabel('Notifications, new'), findsOneWidget);
      expect(find.byKey(const ValueKey('bellDot')), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Notifications, new'));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationsScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(InboxScreen), findsOneWidget);
      expect(find.byKey(const ValueKey('bellDot')), findsNothing);
      expect(find.bySemanticsLabel('Notifications'), findsOneWidget);
    });

    testWidgets('a match opens its chat', (tester) async {
      final fake = FakeNotificationsRepository(items: [_n('m1', NotificationKind.match, at: DateTime.now())]);
      await pumpRouted(tester, location: Routes.notifications, notifications: fake);

      await tester.tap(find.textContaining("It's a double!"));
      await tester.pumpAndSettle();
      expect(find.byType(ChatScreen), findsOneWidget);
    });

    testWidgets('a like to veto opens the Inbox', (tester) async {
      final fake = FakeNotificationsRepository(
        items: [_n('l1', NotificationKind.likeToVeto, at: DateTime.now(), actor: 'Maya')],
      );
      await pumpRouted(tester, location: Routes.notifications, notifications: fake);

      await tester.tap(find.textContaining('Maya liked'));
      await tester.pumpAndSettle();
      expect(find.byType(InboxScreen), findsOneWidget);
    });
  });

  group('Notification logic', () {
    final l10n = AppLocalizationsEn();

    test('a database row becomes a notification', () {
      final n = AppNotification.fromJson({
        'id': 'n1',
        'kind': 'like_to_veto',
        'duo_id': 'd1',
        'like_id': 'l1',
        'match_id': null,
        'data': {
          'duo_name': null,
          'names': ['Jess', 'Priya'],
          'actor': 'Maya',
        },
        'created_at': '2026-12-14T18:00:00+00:00',
        'read_at': null,
      });
      expect(n.kind, NotificationKind.likeToVeto);
      expect(n.data.actor, 'Maya');
      expect(n.unread, isTrue);
      expect(notificationText(l10n, n), 'Maya liked Jess & Priya. Veto?');
    });

    test('ages read naturally', () {
      expect(notificationAge(l10n, _now.subtract(const Duration(seconds: 20)), _now), 'Just now');
      expect(notificationAge(l10n, _now.subtract(const Duration(minutes: 5)), _now), '5m ago');
      expect(notificationAge(l10n, _now.subtract(const Duration(hours: 13)), _now), '13h ago');
      expect(notificationAge(l10n, DateTime(2026, 12, 13, 23), _now), 'Yesterday');
      expect(notificationAge(l10n, DateTime(2026, 12, 10, 9), _now), '4 days ago');
      expect(notificationAge(l10n, DateTime(2026, 11, 2, 9), _now), 'Nov 2');
    });

    test('a match without a new color says just that', () {
      expect(
        notificationText(l10n, _n('m', NotificationKind.match, at: _now, duoName: 'Taco Night')),
        "It's a double! You two matched with Taco Night.",
      );
    });
  });
}
