import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure_messages.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/dd_colors.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/theme/dd_typography.dart';
import '../../../l10n/app_localizations.dart';
import '../../safety/presentation/widgets/report_controls.dart';
import 'delete_account_controller.dart';

/// D14 delete account: what happens, then a fresh email code, then the deletion.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _close() => context.canPop() ? context.pop() : context.goNamed(RouteNames.me);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(deleteAccountControllerProvider);
    final controller = ref.read(deleteAccountControllerProvider.notifier);
    final email = controller.email ?? '';
    final failure = state.failure;
    final isCode = state.step == DeleteStep.code;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(icon: const Icon(Icons.arrow_back), tooltip: l10n.back, onPressed: _close),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: DdSpace.s5, vertical: DdSpace.s4),
          children: [
            Semantics(header: true, child: Text(isCode ? l10n.deleteCodeTitle : l10n.deleteTitle, style: DdText.h2)),
            const SizedBox(height: DdSpace.s3),
            if (isCode) ...[
              Text(l10n.deleteCodeSubtitle(email), style: DdText.bodyText.copyWith(color: DdColors.inkMuted)),
              const SizedBox(height: DdSpace.s6),
              Text(l10n.signInCodeLabel, style: DdText.label),
              const SizedBox(height: DdSpace.s2),
              TextField(
                key: const ValueKey('deleteCode'),
                controller: _code,
                autofocus: true,
                enabled: !state.verified,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                style: DdText.bodyText,
                decoration: InputDecoration(
                  errorText: failure == null ? null : failureMessage(l10n, failure),
                  errorMaxLines: 3,
                ),
              ),
              if (state.codeResent) ...[
                const SizedBox(height: DdSpace.s2),
                Semantics(liveRegion: true, child: Text(l10n.deleteCodeResent, style: DdText.caption)),
              ],
            ] else ...[
              Text(l10n.deleteBody, style: DdText.bodyText),
              const SizedBox(height: DdSpace.s4),
              for (final point in [
                l10n.deletePointProfile,
                l10n.deletePointDuos,
                l10n.deletePointFriends,
                l10n.deletePointTiming,
              ])
                _Point(text: point),
              const SizedBox(height: DdSpace.s4),
              Text(l10n.deleteCodeExplain(email), style: DdText.bodyText.copyWith(color: DdColors.inkMuted)),
              if (failure != null) ...[
                const SizedBox(height: DdSpace.s3),
                Semantics(
                  liveRegion: true,
                  child: Text(failureMessage(l10n, failure), style: DdText.bodyText.copyWith(color: DdColors.danger)),
                ),
              ],
            ],
            const SizedBox(height: DdSpace.s6),
            DangerButton(
              label: isCode ? l10n.deleteConfirm : l10n.deleteSendCode,
              loading: state.busy,
              onPressed: () => isCode ? controller.confirm(_code.text) : controller.sendCode(),
            ),
            const SizedBox(height: DdSpace.s2),
            if (isCode && !state.verified)
              TextButton(
                onPressed: state.busy ? null : () => controller.sendCode(resend: true),
                child: Text(l10n.deleteResend),
              ),
            TextButton(onPressed: state.busy ? null : _close, child: Text(l10n.deleteKeep)),
            const SizedBox(height: DdSpace.s8),
          ],
        ),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: DdSpace.s3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(top: DdSpace.s2, right: DdSpace.s3),
            child: Container(
              width: DdSize.radioDot,
              height: DdSize.radioDot,
              decoration: const BoxDecoration(color: DdColors.pinkStrong, shape: BoxShape.circle),
            ),
          ),
        ),
        Expanded(child: Text(text, style: DdText.bodyText)),
      ],
    ),
  );
}
