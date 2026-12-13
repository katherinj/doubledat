import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/dd_colors.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/theme/dd_typography.dart';
import '../../../core/widgets/dd_primary_button.dart';
import '../../../l10n/app_localizations.dart';
import 'sign_in_controller.dart';

/// Email-code sign-in: one screen, two steps (email, then the 6-digit code).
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

  String? _errorText(AppLocalizations l10n, Failure? failure) => failure == null ? null : failureMessage(l10n, failure);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(signInControllerProvider);
    final controller = ref.read(signInControllerProvider.notifier);
    final isCode = state.step == SignInStep.code;

    ref.listen(signInControllerProvider.select((s) => s.codeResent), (_, resent) {
      if (resent) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.signInCodeResent)));
    });

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          tooltip: l10n.back,
          icon: const Icon(Icons.arrow_back),
          onPressed: isCode ? controller.useDifferentEmail : () => context.goNamed(RouteNames.welcome),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: DdSpace.s6),
          children: [
            Text(isCode ? l10n.signInCodeTitle : l10n.signInTitle, style: DdText.h2),
            const SizedBox(height: DdSpace.s2),
            Text(
              isCode ? l10n.signInCodeSubtitle(state.email) : l10n.signInSubtitle,
              style: DdText.bodyText.copyWith(color: DdColors.inkMuted),
            ),
            const SizedBox(height: DdSpace.s6),
            Text(isCode ? l10n.signInCodeLabel : l10n.signInEmailLabel, style: DdText.label),
            const SizedBox(height: DdSpace.s2),
            if (isCode)
              TextField(
                key: const ValueKey('code'),
                controller: _code,
                autofocus: true,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                style: DdText.bodyText,
                decoration: InputDecoration(errorText: _errorText(l10n, state.failure), errorMaxLines: 3),
                onSubmitted: controller.verify,
              )
            else
              TextField(
                key: const ValueKey('email'),
                controller: _email,
                autofocus: true,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                autocorrect: false,
                style: DdText.bodyText,
                decoration: InputDecoration(errorText: _errorText(l10n, state.failure), errorMaxLines: 3),
                onSubmitted: controller.sendCode,
              ),
            const SizedBox(height: DdSpace.s6),
            DdPrimaryButton(
              label: isCode ? l10n.signInVerify : l10n.signInSendCode,
              loading: state.busy,
              onPressed: () => isCode ? controller.verify(_code.text) : controller.sendCode(_email.text),
            ),
            if (isCode) ...[
              const SizedBox(height: DdSpace.s2),
              TextButton(onPressed: state.busy ? null : controller.resendCode, child: Text(l10n.signInResend)),
              TextButton(onPressed: controller.useDifferentEmail, child: Text(l10n.signInUseDifferentEmail)),
            ],
            const SizedBox(height: DdSpace.s8),
          ],
        ),
      ),
    );
  }
}
