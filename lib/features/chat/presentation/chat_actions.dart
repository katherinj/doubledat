import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/router/routes.dart';
import '../../../core/telemetry/analytics.dart';
import '../../../core/widgets/dd_action_sheet.dart';
import '../../../l10n/app_localizations.dart';
import '../../matching/data/matching_repository.dart';
import '../../matching/domain/matching.dart';
import '../../safety/data/safety_repository.dart';
import '../../safety/domain/safety.dart';
import '../../safety/presentation/confirm_dialog.dart';
import '../../safety/presentation/report_sheet.dart';
import '../data/chat_repository.dart';

enum _ChatAction { report, unmatch }

/// The chat header's ⋯ menu: report (and optionally block) the other duo, or unmatch. Blocking or unmatching
/// ends the match, so the chat closes and the person lands on the Inbox; a report alone leaves the chat open.
Future<void> openChatMenu(BuildContext context, WidgetRef ref, {required DuoMatch match, required String title}) async {
  final l10n = AppLocalizations.of(context);
  final action = await showDdActionSheet(context, [
    (value: _ChatAction.report, label: l10n.chatMenuReport, icon: Icons.flag_outlined, danger: true),
    (value: _ChatAction.unmatch, label: l10n.chatMenuUnmatch, icon: Icons.close, danger: false),
  ]);
  if (action == null || !context.mounted) return;

  switch (action) {
    case _ChatAction.report:
      final blocked = await showReportSheet(context, DuoReport(duoId: match.theirDuo.id, name: title));
      if (blocked == true && context.mounted) _leaveChat(context, ref);
    case _ChatAction.unmatch:
      final sure = await confirmDestructive(
        context,
        title: l10n.unmatchTitle(title),
        body: l10n.unmatchBody,
        confirm: l10n.unmatchConfirm,
      );
      if (!sure || !context.mounted) return;
      try {
        await ref.read(safetyRepositoryProvider).unmatch(match.id);
        ref.read(analyticsProvider).track(AnalyticsEvent.unmatched);
        if (context.mounted) _leaveChat(context, ref);
      } on Failure catch (failure) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(failureMessage(l10n, failure))));
      }
  }
}

/// Long-press on someone else's message: report it, and optionally block whoever sent it. Blocking ends the
/// match, so the chat closes.
Future<void> reportMessage(
  BuildContext context,
  WidgetRef ref, {
  required int messageId,
  required String senderName,
  required String body,
}) async {
  final blocked = await showReportSheet(
    context,
    MessageReport(messageId: messageId, senderName: senderName, body: body),
  );
  if (blocked == true && context.mounted) _leaveChat(context, ref);
}

void _leaveChat(BuildContext context, WidgetRef ref) {
  ref
    ..invalidate(myMatchesProvider)
    ..invalidate(myChatsProvider)
    ..invalidate(myLikesProvider);
  context.goNamed(RouteNames.inbox);
}
