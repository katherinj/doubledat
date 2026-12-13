import 'package:double_dat/core/theme/dd_theme.dart';
import 'package:double_dat/features/account/data/account_repository.dart';
import 'package:double_dat/features/account/data/export_sharer.dart';
import 'package:double_dat/features/auth/data/auth_repository.dart';
import 'package:double_dat/features/chat/data/chat_repository.dart';
import 'package:double_dat/features/duos/data/duos_repository.dart';
import 'package:double_dat/features/matching/data/matching_repository.dart';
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
}) => [
  authRepositoryProvider.overrideWith((ref) => auth),
  profileRepositoryProvider.overrideWith((ref) => profiles),
  duosRepositoryProvider.overrideWith((ref) => duos ?? FakeDuosRepository(profiles: profiles)),
  matchingRepositoryProvider.overrideWith((ref) => matching ?? FakeMatchingRepository()),
  chatRepositoryProvider.overrideWith((ref) => chat ?? FakeChatRepository()),
  safetyRepositoryProvider.overrideWith((ref) => safety ?? FakeSafetyRepository(matching: matching, duos: duos)),
  accountRepositoryProvider.overrideWith((ref) => account ?? FakeAccountRepository()),
  exportSharerProvider.overrideWith((ref) => sharer ?? FakeExportSharer()),
];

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
