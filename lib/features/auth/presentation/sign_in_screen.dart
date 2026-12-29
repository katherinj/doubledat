import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure_messages.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/widgets/sticker/dd_sticker_choice.dart';
import '../../../core/widgets/sticker/dd_sticker_field.dart';
import '../../../core/widgets/sticker/dd_sticker_step.dart';
import '../../../l10n/app_localizations.dart';
import 'sign_in_controller.dart';
import 'widgets/password_field.dart';

/// Signing in with an email and password. A forgotten (or never set) password starts with an email code instead.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    await ref.read(signInControllerProvider.notifier).signIn(_email.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(signInControllerProvider);
    return DdStickerStep(
      heading: l10n.passwordSignInTitle,
      subtitle: l10n.passwordSignInSubtitle,
      backLabel: l10n.back,
      onBack: state.busy ? null : () => context.goNamed(RouteNames.welcome),
      actionLabel: l10n.welcomeSignIn,
      loading: state.busy,
      onAction: _signIn,
      error: switch (state.failure) {
        final failure? => failureMessage(l10n, failure),
        null => null,
      },
      children: [
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DdStickerField(
                key: const ValueKey('email'),
                controller: _email,
                label: l10n.signInEmailLabel,
                hint: l10n.signInEmailHint,
                autocorrect: false,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username, AutofillHints.email],
              ),
              const SizedBox(height: DdSpace.s4),
              PasswordField(
                key: const ValueKey('password'),
                controller: _password,
                label: l10n.passwordLabel,
                autofillHint: AutofillHints.password,
                onSubmitted: (_) => _signIn(),
              ),
            ],
          ),
        ),
        const SizedBox(height: DdSpace.s3),
        DdStickerLink(
          label: l10n.passwordForgot,
          onPressed: state.busy ? null : () => context.goNamed(RouteNames.forgotPassword),
        ),
      ],
    );
  }
}
