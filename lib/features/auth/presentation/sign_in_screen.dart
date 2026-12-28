import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure_messages.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/theme/dd_sticker.dart';
import '../../../core/widgets/sticker/dd_sticker_choice.dart';
import '../../../core/widgets/sticker/dd_sticker_code_field.dart';
import '../../../core/widgets/sticker/dd_sticker_field.dart';
import '../../../core/widgets/sticker/dd_sticker_step.dart';
import '../../../l10n/app_localizations.dart';
import 'sign_in_controller.dart';
import 'widgets/resend_code.dart';

/// Email-code sign-in in the sticker look: one screen, two steps (email, then the 6-digit code).
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  void _useDifferentEmail() {
    _code.clear();
    ref.read(signInControllerProvider.notifier).useDifferentEmail();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(signInControllerProvider);
    ref.listen(signInControllerProvider.select((s) => s.codeResent), (_, resent) {
      if (resent) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.signInCodeResent)));
    });
    return state.step == SignInStep.code ? _codeStep(l10n, state) : _emailStep(l10n, state);
  }

  String? _error(AppLocalizations l10n, SignInState state) => switch (state.failure) {
    final failure? => failureMessage(l10n, failure),
    null => null,
  };

  Widget _emailStep(AppLocalizations l10n, SignInState state) {
    final controller = ref.read(signInControllerProvider.notifier);
    return DdStickerStep(
      key: const ValueKey(SignInStep.email),
      heading: l10n.signInTitle,
      subtitle: l10n.signInSubtitle,
      note: l10n.signInPrivacy,
      backLabel: l10n.back,
      onBack: () => context.goNamed(RouteNames.welcome),
      actionLabel: l10n.signInSendCode,
      loading: state.busy,
      onAction: () => controller.sendCode(_email.text),
      error: _error(l10n, state),
      children: [
        DdStickerField(
          key: const ValueKey('email'),
          controller: _email,
          label: l10n.signInEmailLabel,
          hint: l10n.signInEmailHint,
          autofocus: true,
          autocorrect: false,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          onSubmitted: controller.sendCode,
        ),
      ],
    );
  }

  Widget _codeStep(AppLocalizations l10n, SignInState state) {
    final controller = ref.read(signInControllerProvider.notifier);
    return DdStickerStep(
      key: const ValueKey(SignInStep.code),
      heading: l10n.signInCodeTitle,
      subtitle: l10n.signInCodeSubtitle(state.email),
      note: l10n.signInCodePrivacy,
      backLabel: l10n.back,
      onBack: state.busy ? null : _useDifferentEmail,
      actionLabel: l10n.signInVerify,
      loading: state.busy,
      onAction: () => controller.verify(_code.text),
      error: _error(l10n, state),
      footer: Text(l10n.signInCodeOnce, textAlign: TextAlign.center, style: DdSticker.note),
      children: [
        DdStickerCodeField(controller: _code, label: l10n.signInCodeLabel, onCompleted: controller.verify),
        const SizedBox(height: DdSpace.s4),
        // Starts counting again for each code sent.
        ResendCode(key: ValueKey(state.codesSent), onResend: state.busy ? null : controller.resendCode),
        Text(l10n.signInCodeExpiry, textAlign: TextAlign.center, style: DdSticker.note),
        DdStickerLink(label: l10n.signInUseDifferentEmail, onPressed: state.busy ? null : _useDifferentEmail),
      ],
    );
  }
}
