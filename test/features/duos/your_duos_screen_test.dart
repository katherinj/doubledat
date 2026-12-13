import 'dart:async';

import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/core/router/routes.dart';
import 'package:double_dat/features/duos/domain/duo.dart';
import 'package:double_dat/features/duos/presentation/your_duos_screen.dart';
import 'package:double_dat/features/profile/domain/profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_routed.dart';

MyDuo activeDuo(String id, String color, {String partnerName = 'Maya', String? name, bool groupHang = false}) => MyDuo(
  myId: kat.id,
  partner: Profile(id: 'p-$id', firstName: partnerName),
  duo: Duo(
    id: id,
    memberA: kat.id,
    memberB: 'p-$id',
    invitedBy: kat.id,
    name: name,
    color: color,
    status: DuoStatus.active,
    groupHangOk: groupHang,
  ),
);

MyDuo pendingDuo({required bool iInvited}) => MyDuo(
  myId: kat.id,
  partner: const Profile(id: 'p-pending', firstName: 'Jess'),
  duo: Duo(
    id: 'pending',
    memberA: kat.id,
    memberB: 'p-pending',
    invitedBy: iInvited ? kat.id : 'p-pending',
    status: DuoStatus.pending,
  ),
);

void main() {
  testWidgets('a person with a profile lands on Your duos', (tester) async {
    await pumpRouted(tester);
    expect(find.text('Your duos'), findsOneWidget);
  });

  testWidgets('shows a spinner while duos load', (tester) async {
    final duos = FakeDuosRepository()..fetchGate = Completer<void>();
    await pumpRouted(tester, duos: duos, settle: false, location: Routes.duos);
    expect(
      find.descendant(of: find.byType(YourDuosScreen), matching: find.byType(CircularProgressIndicator)),
      findsOneWidget,
    );
    duos.fetchGate?.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('with no duos, invites you to make your first one', (tester) async {
    await pumpRouted(tester);
    expect(find.text('Make your first duo'), findsOneWidget);
    expect(find.text('Make a duo'), findsOneWidget);
    expect(find.text("Have a code? Join a friend's duo"), findsOneWidget);
  });

  testWidgets('shows a friendly error and recovers on try again', (tester) async {
    final duos = FakeDuosRepository()..fetchFailure = const NetworkFailure();
    await pumpRouted(tester, duos: duos);
    expect(find.text("We couldn't reach Double Dat. Check your connection and try again."), findsOneWidget);
    duos.fetchFailure = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Make your first duo'), findsOneWidget);
  });

  testWidgets('lists duos with names, badges and a slot for another', (tester) async {
    final profiles = FakeProfileRepository(profile: kat.copyWith(backgroundColor: 'pink'));
    final duos = FakeDuosRepository(
      profiles: profiles,
      duos: [
        activeDuo('a', 'pink', name: 'The Taco Twins'),
        activeDuo('b', 'blue', partnerName: 'Alex', groupHang: true),
      ],
    );
    await pumpRouted(tester, profiles: profiles, duos: duos);
    expect(find.text('You & Maya'), findsOneWidget);
    expect(find.text('The Taco Twins'), findsOneWidget);
    expect(find.text('You & Alex'), findsOneWidget);
    expect(find.text('2 of 3'), findsOneWidget);
    expect(find.text('Background'), findsOneWidget);
    expect(find.text('Group hang'), findsOneWidget);
    expect(find.text('Make another duo'), findsOneWidget);
  });

  testWidgets('with 3 duos there is no slot for another', (tester) async {
    final duos = FakeDuosRepository(
      duos: [
        activeDuo('a', 'pink'),
        activeDuo('b', 'blue', partnerName: 'Alex'),
        activeDuo('c', 'mint', partnerName: 'Sam'),
      ],
    );
    await pumpRouted(tester, duos: duos);
    expect(find.text('3 of 3'), findsOneWidget);
    expect(find.text('Make another duo'), findsNothing);
  });

  testWidgets('a pending duo I invited asks me to set it up', (tester) async {
    await pumpRouted(tester, duos: FakeDuosRepository(duos: [pendingDuo(iInvited: true)]));
    expect(find.text('Jess joined. Name your duo and pick its color.'), findsOneWidget);
    await tester.tap(find.text('Set up duo'));
    await tester.pumpAndSettle();
    expect(find.text('Pick your duo color'), findsOneWidget);
  });

  testWidgets('a pending duo my friend invited says they will set it up', (tester) async {
    await pumpRouted(tester, duos: FakeDuosRepository(duos: [pendingDuo(iInvited: false)]));
    expect(find.text('Waiting for Jess to name your duo and pick its color.'), findsOneWidget);
    expect(find.text('Set up duo'), findsNothing);
  });

  testWidgets('duo cards fit at 200% text size', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpRouted(
      tester,
      duos: FakeDuosRepository(
        duos: [
          activeDuo('a', 'pink', name: 'The Taco Twins'),
          pendingDuo(iInvited: true),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('You & Maya'), findsOneWidget);
  });
}
