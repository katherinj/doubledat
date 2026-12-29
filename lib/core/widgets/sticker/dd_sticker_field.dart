import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/dd_spacing.dart';
import '../../theme/dd_sticker.dart';

/// A cream text box with a label above it, on the sticker blue or cream. The hint goes away while someone is in the
/// box, and comes back if they leave it empty.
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
    this.obscured = false,
    this.trailing,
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

  /// Shows dots, for passwords.
  final bool obscured;

  /// A button at the end of the box.
  final Widget? trailing;

  @override
  State<DdStickerField> createState() => _DdStickerFieldState();
}

class _DdStickerFieldState extends State<DdStickerField> {
  /// Used when the parent doesn't pass one.
  final _ownFocus = FocusNode();

  FocusNode get _focus => widget.focusNode ?? _ownFocus;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_refresh);
  }

  @override
  void didUpdateWidget(DdStickerField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode == widget.focusNode) return;
    (oldWidget.focusNode ?? _ownFocus).removeListener(_refresh);
    _focus.addListener(_refresh);
  }

  @override
  void dispose() {
    _focus.removeListener(_refresh);
    _ownFocus.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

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
      Container(
        constraints: const BoxConstraints(minHeight: DdSticker.fieldHeight),
        alignment: Alignment.center,
        // A button brings its own space, so the box stays as tall as the others.
        padding: EdgeInsets.symmetric(horizontal: DdSpace.s3, vertical: widget.trailing == null ? DdSpace.s2 : 0),
        decoration: DdSticker.box(radius: DdSticker.fieldRadius),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                label: widget.label,
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  autofocus: widget.autofocus,
                  autocorrect: widget.autocorrect,
                  keyboardType: widget.keyboardType,
                  textCapitalization: widget.textCapitalization,
                  textInputAction: widget.textInputAction,
                  autofillHints: widget.autofillHints,
                  inputFormatters: widget.inputFormatters,
                  textAlign: widget.textAlign,
                  obscureText: widget.obscured,
                  minLines: 1,
                  maxLines: widget.maxLines,
                  style: DdSticker.input,
                  cursorColor: DdSticker.pink,
                  decoration: DdSticker.fieldDecoration(hint: _focus.hasFocus ? null : widget.hint),
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                ),
              ),
            ),
            ?widget.trailing,
          ],
        ),
      ),
    ],
  );
}
