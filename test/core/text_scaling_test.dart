import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/core/router/routes.dart';
import 'package:double_dat/features/auth/presentation/email_code_screen.dart';
import 'package:double_dat/features/auth/presentation/set_password_screen.dart';
import 'package:double_dat/features/auth/presentation/sign_in_screen.dart';
import 'package:double_dat/features/duos/presentation/widgets/invite_code_tiles.dart';
import 'package:double_dat/features/profile/domain/profile.dart';
import 'package:double_dat/features/profile/domain/profile_answers.dart';
import 'package:double_dat/features/profile/domain/profile_checks.dart';
import 'package:double_dat/features/profile/presentation/edit_profile_screen.dart';
import 'package:double_dat/features/profile/presentation/profile_setup_controller.dart';
import 'package:double_dat/features/profile/presentation/profile_setup_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_app.dart';
import '../helpers/pump_routed.dart';

/// Setup opened on one step, with an answered prompt to show.
class _SetupAt extends ProfileSetupController {
  _SetupAt(this.step);

  final SetupStep step;

  @override
  ProfileSetupState build() => ProfileSetupState(
    step: step,
    answers: const ProfileAnswers(
      heightCm: 168,
      prompts: [PromptAnswer(prompt: 'best_story', answer: 'got lost in Lisbon')],
    ),
    failure: const NetworkFailure(),
  );
}

/// Text must scale to 200% on a small phone without overflowing (DD-UXD-001 section 7).
void main() {
  for (final (name, screen) in [
    ('email code', const EmailCodeScreen() as Widget),
    ('sign-in', const SignInScreen()),
    ('set password', const SetPasswordScreen()),
    ('edit profile', const EditProfileScreen()),
  ]) {
    testWidgets('$name fits a small phone at 200% text size', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await pumpScreen(tester, screen, profiles: FakeProfileRepository(profile: kat));
      expect(tester.takeException(), isNull);
    });
  }

  for (final step in SetupStep.values) {
    testWidgets('setup step ${step.name} fits a small phone at 200% text size', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await pumpScreen(
        tester,
        const ProfileSetupScreen(),
        extraOverrides: [profileSetupControllerProvider.overrideWith(() => _SetupAt(step))],
      );
      expect(tester.takeException(), isNull);
      final semantics = tester.ensureSemantics();
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });
  }

  testWidgets('an invite code fits a small phone at 200% text size', (tester) async {
    tester.view.physicalSize = const Size(960, 1920);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await pumpRouted(tester, location: Routes.makeDuo);
    await tester.ensureVisible(find.text('Get an invite code'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get an invite code'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(InviteCodeTiles));
    await tester.pumpAndSettle();
    final semantics = tester.ensureSemantics();
    expect(find.bySemanticsLabel('Invite code X O 4 8 2 9 1 1'), findsOneWidget);
    semantics.dispose();
    expect(tester.takeException(), isNull);
  });
}
