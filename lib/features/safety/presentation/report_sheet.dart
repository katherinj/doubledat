import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/telemetry/analytics.dart';
import '../../../core/theme/dd_colors.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/theme/dd_typography.dart';
import '../../../l10n/app_localizations.dart';
import '../data/safety_repository.dart';
import '../domain/safety.dart';
import 'widgets/report_controls.dart';

/// Opens the D12 report sheet. Completes with whether the person also blocked, or null if they closed it
/// without sending a report.
Future<bool?> showReportSheet(BuildContext context, ReportTarget target) => showModalBottomSheet<bool>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  // Over the whole screen, tab bar included, not just the tab it was opened from.
  useRootNavigator: true,
  showDragHandle: true,
  backgroundColor: DdColors.surface,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(DdRadius.sheet))),
  builder: (_) => ReportSheet(target: target),
);

/// D12 Report or block: a reason, a block toggle (on by default) and a destructive send button, then a short
/// thank-you. The reported side is never told.
class ReportSheet extends ConsumerStatefulWidget {
  const ReportSheet({super.key, required this.target});

  final ReportTarget target;

  @override
  ConsumerState<ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends ConsumerState<ReportSheet> {
  ReportReason? _reason;
  bool _block = true;
  bool _sending = false;
  bool? _sentWithBlock;
  Failure? _failure;

  Future<void> _send() async {
    final reason = _reason;
    if (reason == null || _sending) return;
    setState(() {
      _sending = true;
      _failure = null;
    });
    try {
      await ref.read(safetyRepositoryProvider).report(widget.target, reason, block: _block);
      ref.read(analyticsProvider).track(AnalyticsEvent.reportFiled);
      if (mounted) setState(() => _sentWithBlock = _block);
    } on Failure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sent = _sentWithBlock;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(DdSpace.s6, 0, DdSpace.s6, DdSpace.s8 + MediaQuery.viewInsetsOf(context).bottom),
      child: sent == null ? _form(l10n) : _sent(l10n, blocked: sent),
    );
  }

  Widget _form(AppLocalizations l10n) {
    final target = widget.target;
    final (title, blockLabel) = switch (target) {
      DuoReport(:final name) => (l10n.reportTitle(name), l10n.reportBlockDuo),
      MessageReport(:final senderName) => (l10n.reportMessageTitle, l10n.reportBlockPerson(senderName)),
    };
    final failure = _failure;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(title, style: DdText.h2)),
        if (target case MessageReport(:final senderName, :final body)) ...[
          const SizedBox(height: DdSpace.s2),
          Text(
            l10n.reportMessageFrom(senderName, body),
            style: DdText.bodySmall.copyWith(fontStyle: FontStyle.italic),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
        const SizedBox(height: DdSpace.s2),
        Text(l10n.reportBody, style: DdText.bodySmall.copyWith(color: DdColors.inkMuted)),
        const SizedBox(height: DdSpace.s4),
        Semantics(
          label: l10n.reportReasonsLabel,
          container: true,
          explicitChildNodes: true,
          child: Column(
            children: [
              for (final reason in ReportReason.values)
                ReasonRow(
                  label: reasonLabel(l10n, reason),
                  selected: reason == _reason,
                  onTap: _sending ? null : () => setState(() => _reason = reason),
                ),
            ],
          ),
        ),
        const SizedBox(height: DdSpace.s3 + 2),
        BlockToggle(
          label: blockLabel,
          hint: l10n.reportBlockHint,
          value: _block,
          onChanged: _sending ? null : (value) => setState(() => _block = value),
        ),
        if (failure != null) ...[
          const SizedBox(height: DdSpace.s3),
          Semantics(
            liveRegion: true,
            child: Text(failureMessage(l10n, failure), style: DdText.bodySmall.copyWith(color: DdColors.danger)),
          ),
        ],
        const SizedBox(height: DdSpace.s4 + 2),
        DangerButton(label: l10n.reportSend, loading: _sending, onPressed: _reason == null ? null : _send),
        const SizedBox(height: DdSpace.s2),
        TextButton(onPressed: _sending ? null : () => Navigator.of(context).pop(), child: Text(l10n.reportCancel)),
      ],
    );
  }

  Widget _sent(AppLocalizations l10n, {required bool blocked}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(header: true, liveRegion: true, child: Text(l10n.reportSentTitle, style: DdText.h2)),
      const SizedBox(height: DdSpace.s2),
      Text(blocked ? l10n.reportSentBlocked : l10n.reportSentBody, style: DdText.bodyText),
      const SizedBox(height: DdSpace.s6),
      FilledButton(onPressed: () => Navigator.of(context).pop(blocked), child: Text(l10n.reportDone)),
    ],
  );
}

String reasonLabel(AppLocalizations l10n, ReportReason reason) => switch (reason) {
  ReportReason.underage => l10n.reportReasonUnderage,
  ReportReason.fakeProfile => l10n.reportReasonFakeProfile,
  ReportReason.harassment => l10n.reportReasonHarassment,
  ReportReason.inappropriate => l10n.reportReasonInappropriate,
  ReportReason.safety => l10n.reportReasonSafety,
  ReportReason.other => l10n.reportReasonOther,
};
