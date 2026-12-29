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
import 'email_code_controller.dart';
import 'widgets/resend_code.dart';

/// Confirming an email in the sticker look: one screen, two steps (email, then the 6-digit code). Choosing a password
/// comes next.
class EmailCodeScreen extends ConsumerStatefulWidget {
  const EmailCodeScreen({super.key, this.purpose = EmailCodePurpose.createAccount});

  final EmailCodePurpose purpose;

  @override
  ConsumerState<EmailCodeScreen> createState() => _EmailCodeScreenState();
}

class _EmailCodeScreenState extends ConsumerState<EmailCodeScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();

  EmailCodeControllerProvider get _provider => emailCodeControllerProvider(widget.purpose);

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  void _useDifferentEmail() {
    _code.clear();
    ref.read(_provider.notifier).useDifferentEmail();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(_provider);
    ref.listen(_provider.select((s) => s.codeResent), (_, resent) {
      if (resent) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.signInCodeResent)));
    });
    return state.step == EmailCodeStep.code ? _codeStep(l10n, state) : _emailStep(l10n, state);
  }

  String? _error(AppLocalizations l10n, EmailCodeState state) => switch (state.failure) {
    final failure? => failureMessage(l10n, failure),
    null => null,
  };

  Widget _emailStep(AppLocalizations l10n, EmailCodeState state) {
    final forgot = widget.purpose == EmailCodePurpose.forgotPassword;
    final controller = ref.read(_provider.notifier);
    return DdStickerStep(
      key: const ValueKey(EmailCodeStep.email),
      heading: l10n.signInTitle,
      subtitle: forgot ? l10n.passwordForgotSubtitle : l10n.signInSubtitle,
      note: l10n.signInPrivacy,
      backLabel: l10n.back,
      onBack: () => context.goNamed(forgot ? RouteNames.signIn : RouteNames.welcome),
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
          autocorrect: false,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          onSubmitted: controller.sendCode,
        ),
      ],
    );
  }

  Widget _codeStep(AppLocalizations l10n, EmailCodeState state) {
    final controller = ref.read(_provider.notifier);
    return DdStickerStep(
      key: const ValueKey(EmailCodeStep.code),
      heading: l10n.signInCodeTitle,
      subtitle: widget.purpose == EmailCodePurpose.forgotPassword
          ? l10n.passwordForgotCodeSubtitle(state.email)
          : l10n.signInCodeSubtitle(state.email),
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
