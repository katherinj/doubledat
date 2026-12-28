import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/core/router/routes.dart';
import 'package:double_dat/features/duos/domain/duo.dart';
import 'package:double_dat/features/profile/domain/profile.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_routed.dart';

FakeDuosRepository _withPinkDuo(FakeProfileRepository profiles) => FakeDuosRepository(
  profiles: profiles,
  duos: [
    MyDuo(
      myId: kat.id,
      partner: const Profile(id: 'maya', firstName: 'Maya'),
      duo: Duo(id: 'd1', memberA: kat.id, memberB: 'maya', invitedBy: kat.id, color: 'pink', status: DuoStatus.active),
    ),
  ],
)..unlocked.addAll(const [UnlockedColor(color: 'pink', sourceDuo: 'd1'), UnlockedColor(color: 'orchid')]);

void main() {
  testWidgets('Me links to the background picker', (tester) async {
    await pumpRouted(tester, location: Routes.me);
    await tester.scrollUntilVisible(find.text('App background'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('App background'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Pick white or any color you\'ve unlocked. Each duo you make unlocks its color, and each match unlocks a mix.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('lists white, unlocked colors with where they came from, and what is still to discover', (tester) async {
    final profiles = FakeProfileRepository(profile: kat);
    await pumpRouted(tester, profiles: profiles, duos: _withPinkDuo(profiles), location: Routes.background);
    expect(find.text('White'), findsOneWidget);
    expect(find.text('Always yours'), findsOneWidget);
    expect(find.text('Unlocked by you & Maya'), findsOneWidget);
    expect(find.text('Unlocked by a match'), findsOneWidget);
    expect(find.text('STILL TO DISCOVER'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Make a duo in this color to unlock it').first, 200);
    expect(find.text('Make a duo in this color to unlock it'), findsWidgets);
  });

  testWidgets('picking an unlocked color makes it the background', (tester) async {
    final profiles = FakeProfileRepository(profile: kat);
    final duos = _withPinkDuo(profiles);
    await pumpRouted(tester, profiles: profiles, duos: duos, location: Routes.background);
    await tester.tap(find.text('Pink'));
    await tester.pumpAndSettle();
    expect(duos.backgrounds, ['pink']);
    expect(profiles.profile?.backgroundColor, 'pink');
  });

  testWidgets('locked colors cannot be picked', (tester) async {
    final profiles = FakeProfileRepository(profile: kat);
    final duos = _withPinkDuo(profiles);
    await pumpRouted(tester, profiles: profiles, duos: duos, location: Routes.background);
    await tester.scrollUntilVisible(find.text('Blue'), 200);
    await tester.tap(find.text('Blue'));
    await tester.pumpAndSettle();
    expect(duos.backgrounds, isEmpty);
  });

  testWidgets('a refused change shows a friendly message', (tester) async {
    final profiles = FakeProfileRepository(profile: kat);
    final duos = _withPinkDuo(profiles)..nextFailure = const DuoFailure(DuoProblem.colorLocked);
    await pumpRouted(tester, profiles: profiles, duos: duos, location: Routes.background);
    await tester.tap(find.text('Pink'));
    await tester.pumpAndSettle();
    expect(find.text("That color isn't unlocked yet."), findsOneWidget);
  });
}
