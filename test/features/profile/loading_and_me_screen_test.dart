import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/features/profile/domain/profile.dart';
import 'package:double_dat/features/profile/presentation/loading_screen.dart';
import 'package:double_dat/features/profile/presentation/me_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('LoadingScreen', () {
    testWidgets('shows a spinner while loading', (tester) async {
      await pumpScreen(tester, const LoadingScreen(), auth: FakeAuthRepository(signedInAs: 'u1'));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows a friendly error and retries when the profile fails to load', (tester) async {
      final profiles = FakeProfileRepository()..fetchFailure = const NetworkFailure();
      await pumpScreen(
        tester,
        const LoadingScreen(),
        auth: FakeAuthRepository(signedInAs: 'u1'),
        profiles: profiles,
      );
      await tester.pumpAndSettle();
      expect(find.text("We couldn't reach Double Dat. Check your connection and try again."), findsOneWidget);

      profiles.fetchFailure = null;
      await tester.tap(find.text('Try again'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });

  group('MeScreen', () {
    const kat = Profile(
      id: 'u1',
      firstName: 'Kat',
      pronouns: ['she/her'],
      genderIdentity: [GenderKeys.woman],
      interestedIn: [GenderKeys.woman, GenderKeys.nonbinary],
      ageMin: 21,
      ageMax: 32,
    );

    testWidgets('shows the profile summary in plain words', (tester) async {
      await pumpScreen(
        tester,
        const MeScreen(),
        auth: FakeAuthRepository(signedInAs: 'u1'),
        profiles: FakeProfileRepository(profile: kat),
      );
      await tester.pumpAndSettle();
      expect(find.text('Kat'), findsOneWidget);
      expect(find.text('she/her'), findsOneWidget);
      expect(find.text('Woman'), findsOneWidget);
      expect(find.text('Women, Nonbinary people'), findsOneWidget);
      expect(find.text('Looking for ages 21–32'), findsOneWidget);
    });

    testWidgets('sign out signs the person out', (tester) async {
      final auth = FakeAuthRepository(signedInAs: 'u1');
      await pumpScreen(
        tester,
        const MeScreen(),
        auth: auth,
        profiles: FakeProfileRepository(profile: kat),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Sign out'), 200, scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      expect(auth.currentUserId, isNull);
    });
  });
}
