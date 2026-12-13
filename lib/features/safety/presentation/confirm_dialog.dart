import 'package:material_ui/material_ui.dart';

import '../../../core/theme/dd_colors.dart';
import '../../../core/theme/dd_typography.dart';
import '../../../l10n/app_localizations.dart';

/// Asks before something that can't be undone, like unmatching or leaving a duo. The safe choice ("Keep it")
/// comes first and is the default; the destructive one is in the danger color. Completes true to go ahead.
Future<bool> confirmDestructive(
  BuildContext context, {
  required String title,
  required String body,
  required String confirm,
}) async {
  final l10n = AppLocalizations.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title, style: DdText.h3),
      content: Text(body, style: DdText.bodyText),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.keepIt)),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: DdColors.danger),
          child: Text(confirm),
        ),
      ],
    ),
  );
  return result ?? false;
}
