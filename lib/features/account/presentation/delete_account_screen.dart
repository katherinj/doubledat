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
import '../domain/deletion_reason.dart';
import 'delete_account_controller.dart';

/// D14 delete account: what happens, why they're leaving (optional), then typing "delete" to confirm.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _comment = TextEditingController();
  final _word = TextEditingController();
  DeletionReason? _reason;

  @override
  void dispose() {
    _comment.dispose();
    _word.dispose();
    super.dispose();
  }

  void _close() => context.canPop() ? context.pop() : context.goNamed(RouteNames.me);

  void _delete() =>
      ref.read(deleteAccountControllerProvider.notifier).delete(reason: _reason, comment: _comment.text.trim());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(deleteAccountControllerProvider);
    final confirmed = confirmsDeletion(_word.text, l10n.deleteWord);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(icon: const Icon(Icons.arrow_back), tooltip: l10n.back, onPressed: _close),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: DdSpace.s5, vertical: DdSpace.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(header: true, child: Text(l10n.deleteTitle, style: DdText.h2)),
              const SizedBox(height: DdSpace.s3),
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
              _Feedback(
                reason: _reason,
                comment: _comment,
                // Tapping the picked reason again clears it, since answering is optional.
                onReason: state.busy ? null : (reason) => setState(() => _reason = reason == _reason ? null : reason),
              ),
              const SizedBox(height: DdSpace.s6),
              Text(l10n.deleteTypeWord(l10n.deleteWord), style: DdText.label),
              const SizedBox(height: DdSpace.s2),
              Semantics(
                label: l10n.deleteTypeWord(l10n.deleteWord),
                child: TextField(
                  key: const ValueKey('deleteWord'),
                  controller: _word,
                  autocorrect: false,
                  enableSuggestions: false,
                  textCapitalization: TextCapitalization.none,
                  // Scrolls far enough that the delete button shows above the keyboard.
                  scrollPadding: const EdgeInsets.only(bottom: DdSpace.s4 + DdSize.buttonHeight + DdSpace.s4),
                  style: DdText.bodyText,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              if (state.failure case final failure?) ...[
                const SizedBox(height: DdSpace.s3),
                Semantics(
                  liveRegion: true,
                  child: Text(failureMessage(l10n, failure), style: DdText.bodyText.copyWith(color: DdColors.danger)),
                ),
              ],
              const SizedBox(height: DdSpace.s4),
              DangerButton(label: l10n.deleteConfirm, loading: state.busy, onPressed: confirmed ? _delete : null),
              const SizedBox(height: DdSpace.s2),
              TextButton(onPressed: state.busy ? null : _close, child: Text(l10n.deleteKeep)),
              const SizedBox(height: DdSpace.s8),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Why are you leaving?": reasons to pick from and a comment, both optional.
class _Feedback extends StatelessWidget {
  const _Feedback({required this.reason, required this.comment, required this.onReason});

  final DeletionReason? reason;
  final TextEditingController comment;
  final ValueChanged<DeletionReason>? onReason;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onReason = this.onReason;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(l10n.deleteWhyTitle, style: DdText.h3)),
        const SizedBox(height: DdSpace.s1),
        Text(l10n.deleteWhyBody, style: DdText.bodySmall.copyWith(color: DdColors.inkMuted)),
        const SizedBox(height: DdSpace.s2),
        for (final option in DeletionReason.values)
          ReasonRow(
            label: deletionReasonLabel(l10n, option),
            selected: option == reason,
            onTap: onReason == null ? null : () => onReason(option),
          ),
        const SizedBox(height: DdSpace.s4),
        Text(l10n.deleteCommentLabel, style: DdText.label),
        const SizedBox(height: DdSpace.s2),
        Semantics(
          label: l10n.deleteCommentLabel,
          child: TextField(
            key: const ValueKey('deleteComment'),
            controller: comment,
            enabled: onReason != null,
            minLines: 2,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [LengthLimitingTextInputFormatter(maxDeletionComment)],
            style: DdText.bodyText,
          ),
        ),
      ],
    );
  }
}

String deletionReasonLabel(AppLocalizations l10n, DeletionReason reason) => switch (reason) {
  DeletionReason.metSomeone => l10n.deleteReasonMetSomeone,
  DeletionReason.fewDuosNearby => l10n.deleteReasonFewDuos,
  DeletionReason.notMyMatches => l10n.deleteReasonMatches,
  DeletionReason.notWorking => l10n.deleteReasonNotWorking,
  DeletionReason.privacySafety => l10n.deleteReasonPrivacy,
  DeletionReason.takingABreak => l10n.deleteReasonBreak,
  DeletionReason.other => l10n.deleteReasonOther,
};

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
