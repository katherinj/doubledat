import 'dart:typed_data';

import 'package:double_dat/core/telemetry/analytics.dart';
import 'package:double_dat/core/theme/dd_theme.dart';
import 'package:double_dat/features/account/data/account_repository.dart';
import 'package:double_dat/features/account/data/export_sharer.dart';
import 'package:double_dat/features/attestation/data/attestation_repository.dart';
import 'package:double_dat/features/auth/data/auth_repository.dart';
import 'package:double_dat/features/chat/data/chat_repository.dart';
import 'package:double_dat/features/duos/data/duos_repository.dart';
import 'package:double_dat/features/location/data/city_lookup.dart';
import 'package:double_dat/features/location/data/device_location.dart';
import 'package:double_dat/features/location/data/discovery_settings_repository.dart';
import 'package:double_dat/features/matching/data/matching_repository.dart';
import 'package:double_dat/features/notifications/data/notifications_repository.dart';
import 'package:double_dat/features/photos/data/photo_picker.dart';
import 'package:double_dat/features/photos/data/photos_repository.dart';
import 'package:double_dat/features/photos/presentation/photo_providers.dart';
import 'package:double_dat/features/profile/data/profile_repository.dart';
import 'package:double_dat/features/safety/data/safety_repository.dart';
import 'package:double_dat/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

/// Provider overrides that replace Supabase with in-memory fakes.
List<Override> fakeOverrides({
  required FakeAuthRepository auth,
  required FakeProfileRepository profiles,
  FakeDuosRepository? duos,
  FakeMatchingRepository? matching,
  FakeChatRepository? chat,
  FakeSafetyRepository? safety,
  FakeAccountRepository? account,
  FakeExportSharer? sharer,
  FakePhotosRepository? photos,
  FakePhotoPicker? picker,
  FakeNotificationsRepository? notifications,
  FakeAttestationRepository? attestation,
  FakeDiscoverySettingsRepository? discovery,
  FakeDeviceLocation? device,
  FakeCityLookup? cities,
}) => [
  analyticsProvider.overrideWith((ref) => FakeAnalytics()),
  authRepositoryProvider.overrideWith((ref) => auth),
  profileRepositoryProvider.overrideWith((ref) => profiles),
  duosRepositoryProvider.overrideWith((ref) => duos ?? FakeDuosRepository(profiles: profiles)),
  matchingRepositoryProvider.overrideWith((ref) => matching ?? FakeMatchingRepository()),
  chatRepositoryProvider.overrideWith((ref) => chat ?? FakeChatRepository()),
  safetyRepositoryProvider.overrideWith((ref) => safety ?? FakeSafetyRepository(matching: matching, duos: duos)),
  accountRepositoryProvider.overrideWith((ref) => account ?? FakeAccountRepository()),
  exportSharerProvider.overrideWith((ref) => sharer ?? FakeExportSharer()),
  photosRepositoryProvider.overrideWith((ref) => photos ?? FakePhotosRepository()),
  photoPickerProvider.overrideWith((ref) => picker ?? FakePhotoPicker()),
  notificationsRepositoryProvider.overrideWith((ref) => notifications ?? FakeNotificationsRepository()),
  attestationRepositoryProvider.overrideWith((ref) => attestation ?? FakeAttestationRepository()),
  discoverySettingsRepositoryProvider.overrideWith((ref) => discovery ?? FakeDiscoverySettingsRepository()),
  deviceLocationProvider.overrideWith((ref) => device ?? FakeDeviceLocation()),
  cityLookupProvider.overrideWith((ref) => cities ?? FakeCityLookup()),
  // A blank in-memory image instead of a download.
  photoImageProvider.overrideWithValue((_) => MemoryImage(transparentPixel)),
];

/// A 1×1 transparent PNG.
final transparentPixel = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, //
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, //
  0x89, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00, //
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, //
  0x42, 0x60, 0x82,
]);

/// Pumps a single screen with the app theme, localization and fake repositories.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  FakeAuthRepository? auth,
  FakeProfileRepository? profiles,
  FakeDuosRepository? duos,
  FakeMatchingRepository? matching,
  FakeChatRepository? chat,
  FakeSafetyRepository? safety,
  FakeAccountRepository? account,
  FakeExportSharer? sharer,
  FakePhotosRepository? photos,
  FakePhotoPicker? picker,
  FakeNotificationsRepository? notifications,
  FakeAttestationRepository? attestation,
  FakeDiscoverySettingsRepository? discovery,
  FakeDeviceLocation? device,
  FakeCityLookup? cities,
  List<Override> extraOverrides = const [],
}) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        ...fakeOverrides(
          auth: auth ?? FakeAuthRepository(),
          profiles: profiles ?? FakeProfileRepository(),
          duos: duos,
          matching: matching,
          chat: chat,
          safety: safety,
          account: account,
          sharer: sharer,
          photos: photos,
          picker: picker,
          notifications: notifications,
          attestation: attestation,
          discovery: discovery,
          device: device,
          cities: cities,
        ),
        ...extraOverrides,
      ],
      child: MaterialApp(
        theme: ddTheme(),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ),
    ),
  );
  await tester.pump();
}

/// Turns Reduce Motion on for one test. The splash's heart beats while the app
/// loads, so a test that waits for the splash to settle uses this; tests of the motion itself don't.
void holdStill(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}
