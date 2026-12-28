import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_sticker.dart';
import '../../../../core/widgets/sticker/dd_sticker_button.dart';
import '../../../../core/widgets/sticker/dd_sticker_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/profile.dart';
import '../profile_labels.dart';

/// Shows the prompts in [keys]. Completes with the one picked, or null if closed.
Future<String?> pickPrompt(BuildContext context, List<String> keys) => _show<String>(context, (context) {
  final l10n = AppLocalizations.of(context);
  return ListView(
    shrinkWrap: true,
    padding: const EdgeInsets.fromLTRB(DdSpace.s4, 0, DdSpace.s4, DdSpace.s6),
    children: [
      Semantics(header: true, child: Text(l10n.promptPick, style: DdSticker.button)),
      const SizedBox(height: DdSpace.s2),
      for (final key in keys)
        ListTile(
          minTileHeight: DdSize.minTouch + DdSpace.s2,
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.prompt(key), style: DdSticker.input),
          trailing: const Icon(Icons.chevron_right, color: DdSticker.ink),
          onTap: () => Navigator.of(context).pop(key),
        ),
    ],
  );
});

/// Asks for the answer to [prompt]. Completes with it, with '' to remove an answer being edited, or with null if
/// closed.
Future<String?> writePromptAnswer(BuildContext context, {required String prompt, String? current}) =>
    _show<String>(context, (_) => _AnswerForm(prompt: prompt, current: current));

Future<T?> _show<T>(BuildContext context, WidgetBuilder builder) => showModalBottomSheet<T>(
  context: context,
  useSafeArea: true,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: DdSticker.cream,
  shape: const RoundedRectangleBorder(
    side: BorderSide(color: DdSticker.ink, width: DdSticker.borderWidth),
    borderRadius: BorderRadius.vertical(top: Radius.circular(DdRadius.sheet)),
  ),
  builder: builder,
);

class _AnswerForm extends StatefulWidget {
  const _AnswerForm({required this.prompt, this.current});

  final String prompt;
  final String? current;

  @override
  State<_AnswerForm> createState() => _AnswerFormState();
}

class _AnswerFormState extends State<_AnswerForm> {
  late final _answer = TextEditingController(text: widget.current);

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  void _done() {
    final answer = _answer.text.trim();
    if (answer.isNotEmpty) Navigator.of(context).pop(answer);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(DdSpace.s6, 0, DdSpace.s6, DdSpace.s6 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DdStickerField(
            key: const ValueKey('promptAnswer'),
            controller: _answer,
            label: l10n.prompt(widget.prompt),
            labelColor: DdSticker.pinkText,
            hint: l10n.promptHint,
            autofocus: true,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [LengthLimitingTextInputFormatter(maxPromptAnswer)],
          ),
          const SizedBox(height: DdSpace.s3),
          ValueListenableBuilder(
            valueListenable: _answer,
            builder: (context, value, _) => Text(
              l10n.promptLength(value.text.characters.length, maxPromptAnswer),
              textAlign: TextAlign.end,
              style: DdSticker.small.copyWith(color: DdSticker.hint),
            ),
          ),
          const SizedBox(height: DdSpace.s3),
          DdStickerButton.primary(label: l10n.promptDone, onPressed: _done),
          if (widget.current != null) ...[
            const SizedBox(height: DdSpace.s2),
            TextButton(
              onPressed: () => Navigator.of(context).pop(''),
              style: TextButton.styleFrom(foregroundColor: DdSticker.ink, textStyle: DdSticker.label),
              child: Text(l10n.promptRemove),
            ),
          ],
        ],
      ),
    );
  }
}
