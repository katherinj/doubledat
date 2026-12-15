import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/telemetry/analytics.dart';
import '../../../core/widgets/dd_action_sheet.dart';
import '../../../l10n/app_localizations.dart';
import '../../chat/data/chat_repository.dart';
import '../../duos/data/duos_repository.dart';
import '../../duos/domain/duo.dart';
import '../../matching/data/matching_repository.dart';
import '../data/safety_repository.dart';
import 'confirm_dialog.dart';

/// A duo card's ⋯ menu on Your duos. Leaving asks first, then dissolves the duo for both friends: its matches
/// end and its likes expire, and the colors stay unlocked.
Future<void> openDuoMenu(BuildContext context, WidgetRef ref, MyDuo myDuo) async {
  final l10n = AppLocalizations.of(context);
  final choice = await showDdActionSheet(context, [
    (value: true, label: l10n.leaveDuoMenu, icon: Icons.logout, danger: true),
  ]);
  if (choice != true || !context.mounted) return;

  final sure = await confirmDestructive(
    context,
    title: l10n.leaveDuoTitle(myDuo.partner?.firstName ?? l10n.duosYourFriend),
    body: l10n.leaveDuoBody,
    confirm: l10n.leaveDuoConfirm,
  );
  if (!sure || !context.mounted) return;

  try {
    await ref.read(safetyRepositoryProvider).leaveDuo(myDuo.duo.id);
    ref.read(analyticsProvider).track(AnalyticsEvent.duoLeft);
    ref
      ..invalidate(myDuosProvider)
      ..invalidate(myMatchesProvider)
      ..invalidate(myChatsProvider)
      ..invalidate(myLikesProvider);
  } on Failure catch (failure) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(failureMessage(l10n, failure))));
  }
}
