import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_typography.dart';
import '../../../../l10n/app_localizations.dart';

/// Asks for one self-described label (1–40 characters). Returns null if cancelled.
Future<String?> showLabelDialog(BuildContext context, {required String title}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _LabelDialog(title: title),
  );
}

class _LabelDialog extends StatefulWidget {
  const _LabelDialog({required this.title});

  final String title;

  @override
  State<_LabelDialog> createState() => _LabelDialogState();
}

class _LabelDialogState extends State<_LabelDialog> {
  final _text = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit(AppLocalizations l10n) {
    final value = _text.text.trim();
    if (value.isEmpty || value.length > 40) {
      setState(() => _error = l10n.errorLabel);
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title, style: DdText.title),
      content: TextField(
        controller: _text,
        autofocus: true,
        maxLength: 40,
        style: DdText.bodyText,
        decoration: InputDecoration(errorText: _error),
        onSubmitted: (_) => _submit(l10n),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.profileCancel)),
        TextButton(onPressed: () => _submit(l10n), child: Text(l10n.profileAddDone)),
      ],
    );
  }
}
