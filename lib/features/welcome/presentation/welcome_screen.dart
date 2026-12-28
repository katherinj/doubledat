import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/theme/dd_sticker.dart';
import '../../../core/widgets/sticker/dd_sticker_button.dart';
import '../../../core/widgets/sticker/dd_sticker_logo.dart';
import '../../../l10n/app_localizations.dart';
import 'widgets/welcome_legal.dart';
import 'widgets/welcome_sparkles.dart';

/// D01 Welcome. Creating an account and signing in both use the email code, so both go to sign-in.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void toSignIn() => context.goNamed(RouteNames.signIn);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: DdSticker.blue,
        body: Stack(
          children: [
            const Positioned.fill(child: WelcomeSparkles()),
            SafeArea(
              minimum: const EdgeInsets.only(top: DdSticker.screenTop, bottom: DdSticker.screenBottom),
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: DdSpace.s6),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Shrinks to fit a narrow screen.
                          const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: DdStickerLogo(width: DdSticker.logoWidth),
                          ),
                          const SizedBox(height: DdSpace.s8),
                          Expanded(
                            child: Center(
                              child: Text(l10n.welcomeTagline, style: DdSticker.tagline, textAlign: TextAlign.center),
                            ),
                          ),
                          const SizedBox(height: DdSpace.s8),
                          DdStickerButton.primary(label: l10n.welcomeCreateAccount, onPressed: toSignIn),
                          const SizedBox(height: DdSpace.s4),
                          DdStickerButton.secondary(label: l10n.welcomeSignIn, onPressed: toSignIn),
                          const SizedBox(height: DdSpace.s4),
                          const WelcomeLegal(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
