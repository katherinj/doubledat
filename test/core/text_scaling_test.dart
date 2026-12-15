import 'package:double_dat/features/auth/presentation/sign_in_screen.dart';
import 'package:double_dat/features/profile/presentation/edit_profile_screen.dart';
import 'package:double_dat/features/profile/presentation/profile_setup_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_app.dart';
import '../helpers/pump_routed.dart';

/// Text must scale to 200% on a small phone without overflowing (DD-UXD-001 section 7).
void main() {
  for (final (name, screen) in [
    ('sign-in', const SignInScreen() as Widget),
    ('profile setup', ProfileSetupScreen(clock: () => DateTime(2026, 12, 13))),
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
}
