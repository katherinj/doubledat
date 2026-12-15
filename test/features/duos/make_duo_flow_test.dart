import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/core/router/routes.dart';
import 'package:double_dat/features/duos/domain/duo.dart';
import 'package:double_dat/features/profile/domain/profile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/pump_routed.dart';

MyDuo _active(String id, String color) => MyDuo(
  myId: kat.id,
  partner: Profile(id: 'p-$id', firstName: 'Friend $id'),
  duo: Duo(id: id, memberA: kat.id, memberB: 'p-$id', invitedBy: kat.id, color: color, status: DuoStatus.active),
);

void main() {
  group('Make a duo', () {
    testWidgets('gets a code to share and copies it', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String?;
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

      await pumpRouted(tester, location: Routes.makeDuo);
      await tester.tap(find.text('Get an invite code'));
      await tester.pumpAndSettle();
      final semantics = tester.ensureSemantics();
      expect(find.bySemanticsLabel('Invite code X O 4 8 2 9 1 1'), findsOneWidget);
      semantics.dispose();
      for (final tile in ['X', 'O', '4', '8', '2', '9']) {
        expect(find.text(tile), findsWidgets);
      }
      expect(find.text('Waiting for your friend to join'), findsOneWidget);

      await tester.tap(find.text('Copy code'));
      await tester.pumpAndSettle();
      expect(copied, 'XO482911');
      expect(find.text('Code copied'), findsOneWidget);
    });

    testWidgets('says so when the friend has not joined yet', (tester) async {
      await pumpRouted(tester, location: Routes.makeDuo);
      await tester.tap(find.text('Get an invite code'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Check again'));
      await tester.pumpAndSettle();
      expect(find.text("Not yet. We'll check again when you come back to the app."), findsOneWidget);
    });

    testWidgets('an expired code offers a new one', (tester) async {
      final duos = FakeDuosRepository()..inviteExpiresAt = DateTime.now().subtract(const Duration(minutes: 1));
      await pumpRouted(tester, duos: duos, location: Routes.makeDuo);
      await tester.tap(find.text('Get an invite code'));
      await tester.pumpAndSettle();
      expect(find.text('This code expired.'), findsOneWidget);
      expect(find.text('Get a new code'), findsOneWidget);
    });

    testWidgets('shows a friendly message when a code cannot be made', (tester) async {
      final duos = FakeDuosRepository()..nextFailure = const DuoFailure(DuoProblem.dailyInviteLimit);
      await pumpRouted(tester, duos: duos, location: Routes.makeDuo);
      await tester.tap(find.text('Get an invite code'));
      await tester.pumpAndSettle();
      expect(find.text("That's enough codes for today. Try again tomorrow."), findsOneWidget);
    });

    testWidgets('with 3 duos explains the limit instead of offering a code', (tester) async {
      final duos = FakeDuosRepository(duos: [_active('a', 'pink'), _active('b', 'blue'), _active('c', 'mint')]);
      await pumpRouted(tester, duos: duos, location: Routes.makeDuo);
      expect(find.text('You have 3 duos'), findsOneWidget);
      expect(find.text('Get an invite code'), findsNothing);
    });

    testWidgets('friend joins, I name the duo and pick pink, then pink is unlocked', (tester) async {
      final fakes = await pumpRouted(tester, location: Routes.makeDuo);
      await tester.tap(find.text('Get an invite code'));
      await tester.pumpAndSettle();
      fakes.duos.friendJoins('invite-1');
      await tester.tap(find.text('Check again'));
      await tester.pumpAndSettle();

      expect(find.text('Joined'), findsOneWidget);
      expect(find.text('Pick a color first'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'The Taco Twins');
      await tester.tap(find.bySemanticsLabel('Pink'));
      await tester.pumpAndSettle();
      expect(find.text('The Taco Twins · preview'), findsOneWidget);

      await tester.ensureVisible(find.text('Create duo + unlock Pink'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create duo + unlock Pink'));
      await tester.pumpAndSettle();
      expect(find.text('Pink unlocked!'), findsOneWidget);
      expect(fakes.duos.duos.single.duo.name, 'The Taco Twins');
      expect(fakes.duos.unlocked.single.color, 'pink');
    });

    testWidgets("colors my other duos use can't be picked", (tester) async {
      final duos = FakeDuosRepository(duos: [_active('a', 'pink')]);
      final fakes = await pumpRouted(tester, duos: duos, location: Routes.makeDuo);
      await tester.tap(find.text('Get an invite code'));
      await tester.pumpAndSettle();
      fakes.duos.friendJoins('invite-1');
      await tester.tap(find.text('Check again'));
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Pink, already used by another of your duos'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Pink, already used by another of your duos'));
      await tester.pumpAndSettle();
      expect(find.text('Pick a color first'), findsOneWidget);
    });

    testWidgets('the set-up screen fits at 200% text size', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final fakes = await pumpRouted(tester, location: Routes.makeDuo);
      await tester.tap(find.text('Get an invite code'));
      await tester.pumpAndSettle();
      fakes.duos.friendJoins('invite-1');
      await tester.ensureVisible(find.text('Check again'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Check again'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Joined'), findsOneWidget);
    });
  });

  group('Color unlocked', () {
    Future<FakeDuosRepository> unlockPink(WidgetTester tester, FakeProfileRepository profiles) async {
      final fakes = await pumpRouted(tester, profiles: profiles, location: Routes.makeDuo);
      await tester.tap(find.text('Get an invite code'));
      await tester.pumpAndSettle();
      fakes.duos.friendJoins('invite-1');
      await tester.tap(find.text('Check again'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Pink'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Create duo + unlock Pink'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create duo + unlock Pink'));
      await tester.pumpAndSettle();
      return fakes.duos;
    }

    testWidgets('making pink my background re-themes the app and marks the duo', (tester) async {
      final profiles = FakeProfileRepository(profile: kat);
      final duos = await unlockPink(tester, profiles);
      expect(find.text('You and Maya now have your own pink page. Want pink across your whole app?'), findsOneWidget);

      await tester.tap(find.text('Make pink my background'));
      await tester.pumpAndSettle();
      expect(duos.backgrounds, ['pink']);
      expect(find.text('Your duos'), findsOneWidget);
      expect(find.text('Background'), findsOneWidget);
    });

    testWidgets('keeping my background changes nothing', (tester) async {
      final profiles = FakeProfileRepository(profile: kat);
      final duos = await unlockPink(tester, profiles);
      await tester.tap(find.text('Keep my background'));
      await tester.pumpAndSettle();
      expect(duos.backgrounds, isEmpty);
      expect(find.text('Your duos'), findsOneWidget);
    });
  });

  group('Join a duo', () {
    testWidgets('rejects a code in the wrong format before sending it', (tester) async {
      final fakes = await pumpRouted(tester, location: Routes.join);
      await tester.enterText(find.byType(TextField), 'abc');
      await tester.tap(find.text('Join duo'));
      await tester.pumpAndSettle();
      expect(find.text('Codes are XO and 6 numbers.'), findsOneWidget);
      expect(fakes.duos.acceptedCodes, isEmpty);
    });

    testWidgets("joins with a friend's code and says who sets it up", (tester) async {
      final fakes = await pumpRouted(tester, location: Routes.join);
      await tester.enterText(find.byType(TextField), 'xo 482-913');
      await tester.tap(find.text('Join duo'));
      await tester.pumpAndSettle();
      expect(fakes.duos.acceptedCodes, ['XO482913']);
      expect(find.text("You're in! Maya will name your duo and pick its color."), findsOneWidget);
      expect(find.text('Waiting for Maya to name your duo and pick its color.'), findsOneWidget);
    });

    testWidgets('explains a used code', (tester) async {
      final duos = FakeDuosRepository()..nextFailure = const DuoFailure(DuoProblem.inviteUsed);
      await pumpRouted(tester, duos: duos, location: Routes.join);
      await tester.enterText(find.byType(TextField), 'XO482913');
      await tester.tap(find.text('Join duo'));
      await tester.pumpAndSettle();
      expect(find.text('That code was already used. Ask your friend for a new one.'), findsOneWidget);
    });

    testWidgets('asks to wait after too many code tries', (tester) async {
      final duos = FakeDuosRepository()..nextFailure = const DuoFailure(DuoProblem.tooManyCodeTries);
      await pumpRouted(tester, duos: duos, location: Routes.join);
      await tester.enterText(find.byType(TextField), 'XO482913');
      await tester.tap(find.text('Join duo'));
      await tester.pumpAndSettle();
      expect(find.text("That's a lot of codes tried. Wait an hour, then try again."), findsOneWidget);
    });

    testWidgets('a code entered before sign-up is used once the profile exists', (tester) async {
      holdStill(tester);
      final auth = FakeAuthRepository();
      final profiles = FakeProfileRepository();
      final fakes = await pumpRouted(tester, auth: auth, profiles: profiles);
      await tester.ensureVisible(find.text('A friend invited me'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('A friend invited me'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'XO482913');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text("What's your email?"), findsOneWidget);

      // Sign in, then the profile appears (as if set up): the join screen opens with the code.
      profiles.profile = kat;
      await tester.enterText(find.byType(EditableText), 'kat@example.test');
      await tester.tap(find.text('Send my code'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), FakeAuthRepository.validCode);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Join a duo'), findsOneWidget);
      expect(find.text('XO482913'), findsOneWidget);

      await tester.tap(find.text('Join duo'));
      await tester.pumpAndSettle();
      expect(fakes.duos.acceptedCodes, ['XO482913']);
      expect(find.text('Your duos'), findsOneWidget);
    });
  });
}
