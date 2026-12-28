import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/dd_spacing.dart';
import '../../theme/dd_sticker.dart';

/// A cream text box with a label above it, on the sticker blue or cream.
class DdStickerField extends StatefulWidget {
  const DdStickerField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.showLabel = true,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.autofocus = false,
    this.autocorrect = true,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.textAlign = TextAlign.start,
    this.maxLines = 1,
    this.labelColor = DdSticker.onBlue,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;

  /// False when something else on the screen shows the label; screen readers still hear it.
  final bool showLabel;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool autocorrect;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final TextAlign textAlign;
  final int maxLines;
  final Color labelColor;

  @override
  State<DdStickerField> createState() => _DdStickerFieldState();
}

class _DdStickerFieldState extends State<DdStickerField> {
  var _focused = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (widget.showLabel) ...[
        ExcludeSemantics(
          child: Text(widget.label, style: DdSticker.label.copyWith(color: widget.labelColor)),
        ),
        const SizedBox(height: DdSpace.s2),
      ],
      Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (focused) => setState(() => _focused = focused),
        child: Container(
          constraints: const BoxConstraints(minHeight: DdSticker.fieldHeight),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: DdSpace.s3, vertical: DdSpace.s2),
          decoration: DdSticker.box(radius: DdSticker.fieldRadius, focused: _focused),
          child: Semantics(
            label: widget.label,
            child: TextField(
              controller: widget.controller,
              focusNode: widget.focusNode,
              autofocus: widget.autofocus,
              autocorrect: widget.autocorrect,
              keyboardType: widget.keyboardType,
              textCapitalization: widget.textCapitalization,
              textInputAction: widget.textInputAction,
              autofillHints: widget.autofillHints,
              inputFormatters: widget.inputFormatters,
              textAlign: widget.textAlign,
              minLines: 1,
              maxLines: widget.maxLines,
              style: DdSticker.input,
              cursorColor: DdSticker.pink,
              decoration: DdSticker.fieldDecoration(hint: widget.hint),
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
            ),
          ),
        ),
      ),
    ],
  );
}
