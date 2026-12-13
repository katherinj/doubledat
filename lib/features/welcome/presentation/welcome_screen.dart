import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/dd_colors.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/theme/dd_typography.dart';
import '../../../core/widgets/dd_logo.dart';
import '../../../core/widgets/dd_primary_button.dart';
import '../../../l10n/app_localizations.dart';
import 'welcome_cards.dart';

/// D01 Welcome. Sign-up and log-in both use the email code, so both go to sign-in.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: DdColors.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: DdSpace.s6),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: DdSpace.s4),
                    const Center(child: DdLogo()),
                    const SizedBox(height: DdSpace.s6),
                    const WelcomeCards(),
                    const SizedBox(height: DdSpace.s6),
                    Text(l10n.welcomeTitle, style: DdText.h1, textAlign: TextAlign.center),
                    const SizedBox(height: DdSpace.s3),
                    Text(
                      l10n.welcomeSubtitle,
                      style: DdText.bodyText.copyWith(color: DdColors.inkMuted),
                      textAlign: TextAlign.center,
                    ),
                    const Spacer(),
                    const SizedBox(height: DdSpace.s6),
                    DdPrimaryButton(label: l10n.welcomeGetStarted, onPressed: () => context.goNamed(RouteNames.signIn)),
                    const SizedBox(height: DdSpace.s2),
                    TextButton(onPressed: () => context.goNamed(RouteNames.join), child: Text(l10n.welcomeInvited)),
                    TextButton(onPressed: () => context.goNamed(RouteNames.signIn), child: Text(l10n.welcomeLogIn)),
                    const SizedBox(height: DdSpace.s4),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
