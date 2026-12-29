import 'package:double_dat/app.dart';
import 'package:double_dat/core/router/app_router.dart';
import 'package:double_dat/core/theme/dd_motion.dart';
import 'package:double_dat/features/profile/domain/profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';
import 'pump_app.dart';

/// A signed-in person with a profile, used by most duo tests.
const kat = Profile(id: FakeAuthRepository.userIdForEmail, firstName: 'Kat');

/// Pumps the whole app on fakes and, if given, opens [location] (signed in as Kat by default).
/// Returns the fakes so tests can inspect and change them.
Future<
  ({
    FakeAuthRepository auth,
    FakeProfileRepository profiles,
    FakeDuosRepository duos,
    FakeMatchingRepository matching,
    FakeChatRepository chat,
    FakeSafetyRepository safety,
    FakeAccountRepository account,
    FakeExportSharer sharer,
    FakePhotosRepository photos,
    FakeNotificationsRepository notifications,
  })
>
pumpRouted(
  WidgetTester tester, {
  String? location,
  FakeAuthRepository? auth,
  FakeProfileRepository? profiles,
  FakeDuosRepository? duos,
  FakeMatchingRepository? matching,
  FakeChatRepository? chat,
  FakeSafetyRepository? safety,
  FakeAccountRepository? account,
  FakeExportSharer? sharer,
  FakePhotosRepository? photos,
  FakeNotificationsRepository? notifications,
  FakeDiscoverySettingsRepository? discovery,
  FakeDeviceLocation? device,
  FakeCityLookup? cities,
  bool settle = true,
}) async {
  final authFake = auth ?? FakeAuthRepository(signedInAs: FakeAuthRepository.userIdForEmail);
  // Welcome's sparkles never stop moving, so tests that start there couldn't settle.
  if (authFake.currentUserId == null) holdStill(tester);
  final profilesFake = profiles ?? FakeProfileRepository(profile: kat);
  final duosFake = duos ?? FakeDuosRepository(profiles: profilesFake);
  final matchingFake = matching ?? FakeMatchingRepository();
  final chatFake = chat ?? FakeChatRepository();
  final safetyFake = safety ?? FakeSafetyRepository(matching: matchingFake, duos: duosFake);
  final accountFake = account ?? FakeAccountRepository();
  final sharerFake = sharer ?? FakeExportSharer();
  final photosFake = photos ?? FakePhotosRepository();
  final notificationsFake = notifications ?? FakeNotificationsRepository();
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: fakeOverrides(
        auth: authFake,
        profiles: profilesFake,
        duos: duosFake,
        matching: matchingFake,
        chat: chatFake,
        safety: safetyFake,
        account: accountFake,
        sharer: sharerFake,
        photos: photosFake,
        notifications: notificationsFake,
        discovery: discovery,
        device: device,
        cities: cities,
      ),
      child: const DoubleDatApp(),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    // The splash stays for one heartbeat.
    await tester.pump(DdMotion.heartbeat + const Duration(milliseconds: 100));
    await tester.pump();
    await tester.pump(DdMotion.screenFade);
  }
  if (location != null) {
    ProviderScope.containerOf(tester.element(find.byType(DoubleDatApp))).read(appRouterProvider).go(location);
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
    }
  }
  return (
    auth: authFake,
    profiles: profilesFake,
    duos: duosFake,
    matching: matchingFake,
    chat: chatFake,
    safety: safetyFake,
    account: accountFake,
    sharer: sharerFake,
    photos: photosFake,
    notifications: notificationsFake,
  );
}
