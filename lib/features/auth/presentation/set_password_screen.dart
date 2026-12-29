import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure_messages.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/theme/dd_sticker.dart';
import '../../../core/widgets/sticker/dd_sticker_step.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/password_rules.dart';
import 'set_password_controller.dart';
import 'widgets/password_field.dart';

/// Choosing a password, right after the email code: for a new account, or when the old one was forgotten.
class SetPasswordScreen extends ConsumerStatefulWidget {
  const SetPasswordScreen({super.key});

  @override
  ConsumerState<SetPasswordScreen> createState() => _SetPasswordScreenState();
}

class _SetPasswordScreenState extends ConsumerState<SetPasswordScreen> {
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await ref.read(setPasswordControllerProvider.notifier).save(_password.text, _confirmation.text);
  }

  void _changed(String _) => setState(() {});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(setPasswordControllerProvider);
    final met = metPasswordRules(_password.text, _confirmation.text);
    return DdStickerStep(
      heading: l10n.passwordSetTitle,
      subtitle: l10n.passwordSetSubtitle,
      note: l10n.passwordPrivacy,
      backLabel: l10n.back,
      onBack: state.busy ? null : ref.read(setPasswordControllerProvider.notifier).leave,
      actionLabel: l10n.setupContinue,
      loading: state.busy,
      onAction: _save,
      error: switch (state.failure) {
        final failure? => failureMessage(l10n, failure),
        null => null,
      },
      footer: Text(l10n.passwordTip, textAlign: TextAlign.center, style: DdSticker.note),
      children: [
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PasswordField(
                key: const ValueKey('password'),
                controller: _password,
                label: l10n.passwordLabel,
                autofillHint: AutofillHints.newPassword,
                textInputAction: TextInputAction.next,
                onChanged: _changed,
              ),
              const SizedBox(height: DdSpace.s4),
              PasswordField(
                key: const ValueKey('confirmPassword'),
                controller: _confirmation,
                label: l10n.passwordConfirm,
                autofillHint: AutofillHints.newPassword,
                onChanged: _changed,
                onSubmitted: (_) => _save(),
              ),
            ],
          ),
        ),
        const SizedBox(height: DdSpace.s4),
        for (final rule in PasswordRule.values)
          _Rule(
            label: switch (rule) {
              PasswordRule.longEnough => l10n.passwordRuleLength(minPasswordLength),
              PasswordRule.notCommon => l10n.passwordRuleCommon,
              PasswordRule.matches => l10n.passwordRuleMatch,
            },
            met: met.contains(rule),
          ),
      ],
    );
  }
}

/// One rule, with a green check once it's met.
class _Rule extends StatelessWidget {
  const _Rule({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: met,
    child: Padding(
      padding: const EdgeInsets.only(bottom: DdSpace.s2),
      child: Row(
        children: [
          Container(
            width: DdSticker.ruleMark,
            height: DdSticker.ruleMark,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: met ? DdSticker.done : null,
              border: met ? null : Border.all(color: DdSticker.onBlue, width: DdSticker.cursorWidth),
            ),
            child: met ? const FittedBox(child: Icon(Icons.check, color: DdSticker.onBlue)) : null,
          ),
          const SizedBox(width: DdSpace.s3),
          Expanded(child: Text(label, style: DdSticker.label)),
        ],
      ),
    ),
  );
}
