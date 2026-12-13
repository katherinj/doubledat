import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/dd_colors.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/theme/dd_typography.dart';
import '../../../core/widgets/dd_logo.dart';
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
                    const SizedBox(height: DdSpace.s6),
                    // Scales down instead of overflowing on a narrow screen at large text sizes.
                    const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ExcludeSemantics(child: _LogoMark()),
                          SizedBox(width: DdSpace.s2 + 2),
                          DdLogo(),
                        ],
                      ),
                    ),
                    const SizedBox(height: DdSpace.s8),
                    const WelcomeCards(),
                    const SizedBox(height: DdSpace.s2),
                    Text(l10n.welcomeTitle, style: DdText.h1, textAlign: TextAlign.center),
                    const SizedBox(height: DdSpace.s3 + 2),
                    Text(
                      l10n.welcomeSubtitle,
                      style: DdText.bodyText.copyWith(color: DdColors.inkMuted),
                      textAlign: TextAlign.center,
                    ),
                    const Spacer(),
                    const SizedBox(height: DdSpace.s6),
                    // D01 is the one screen that previews the pastels on white (DD-UXD-001 6.1).
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: DdColors.pink, foregroundColor: DdColors.ink),
                      onPressed: () => context.goNamed(RouteNames.signIn),
                      child: Text(l10n.welcomeGetStarted),
                    ),
                    const SizedBox(height: DdSpace.s3),
                    OutlinedButton(onPressed: () => context.goNamed(RouteNames.join), child: Text(l10n.welcomeInvited)),
                    const SizedBox(height: DdSpace.s1),
                    TextButton(onPressed: () => context.goNamed(RouteNames.signIn), child: Text(l10n.welcomeLogIn)),
                    const SizedBox(height: DdSpace.s6),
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

/// Two overlapping circles, pink and blue, beside the wordmark.
class _LogoMark extends StatelessWidget {
  const _LogoMark();

  static const _circle = 24.0;
  static const _overlap = 8.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _circle * 2 - _overlap,
      height: _circle,
      child: Stack(
        children: [
          const Positioned(left: 0, child: _Dot(color: DdColors.pink)),
          Positioned(
            left: _circle - _overlap,
            child: _Dot(color: DdColors.blue.withValues(alpha: 0.85)),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: _LogoMark._circle,
    child: DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );
}
