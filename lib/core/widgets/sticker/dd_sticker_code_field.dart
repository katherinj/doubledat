import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/dd_spacing.dart';
import '../../theme/dd_sticker.dart';
import 'dd_sticker_text.dart';

/// Six boxes for a sign-in code after an "XO –" sticker. One invisible text field covers the boxes, so pasting, the
/// keyboard's code suggestion and screen readers all work as usual. The cursor is drawn in the next empty box.
class DdStickerCodeField extends StatefulWidget {
  const DdStickerCodeField({super.key, required this.controller, required this.label, required this.onCompleted});

  final TextEditingController controller;
  final String label;

  /// Called with the code once all six digits are in.
  final ValueChanged<String> onCompleted;

  static const length = 6;

  @override
  State<DdStickerCodeField> createState() => _DdStickerCodeFieldState();
}

class _DdStickerCodeFieldState extends State<DdStickerCodeField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_refresh);
    widget.controller.addListener(_keepCursorLast);
  }

  @override
  void didUpdateWidget(DdStickerCodeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller.removeListener(_keepCursorLast);
    widget.controller.addListener(_keepCursorLast);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_keepCursorLast);
    _focus.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  /// Wherever someone taps, typing goes on from the next empty box.
  void _keepCursorLast() {
    final value = widget.controller.value;
    final end = TextSelection.collapsed(offset: value.text.length);
    if (value.selection != end) widget.controller.value = value.copyWith(selection: end);
    _refresh();
  }

  void _changed(String value) {
    if (value.length == DdStickerCodeField.length) widget.onCompleted(value);
  }

  /// Puts the cursor in and, on iOS, offers Paste. On Android that's press and hold, as in its other text boxes.
  void _tapped() {
    _focus.requestFocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.context?.findAncestorStateOfType<EditableTextState>()?.showToolbar();
    });
  }

  /// Only Paste, and always: the usual menu leaves it out when its last look at the clipboard was before the code was
  /// copied.
  Widget _pasteMenu(BuildContext context, EditableTextState field) => SystemContextMenu.isSupportedByField(field)
      ? SystemContextMenu.editableText(editableTextState: field, items: const [IOSSystemContextMenuItemPaste()])
      : AdaptiveTextSelectionToolbar.buttonItems(
          anchors: field.contextMenuAnchors,
          buttonItems: [
            ContextMenuButtonItem(
              type: ContextMenuButtonType.paste,
              onPressed: () => field.pasteText(SelectionChangedCause.toolbar),
            ),
          ],
        );

  @override
  Widget build(BuildContext context) {
    final text = widget.controller.text;
    return Row(
      children: [
        ExcludeSemantics(
          child: GestureDetector(
            onTap: _tapped,
            behavior: HitTestBehavior.opaque,
            child: const Row(mainAxisSize: MainAxisSize.min, children: [_Prefix(), _Dash()]),
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              ExcludeSemantics(
                child: Row(
                  children: [
                    for (var i = 0; i < DdStickerCodeField.length; i++) ...[
                      if (i > 0) const SizedBox(width: DdSpace.s2 - 2),
                      Expanded(
                        child: _Box(text: i < text.length ? text[i] : '', cursor: _focus.hasFocus && i == text.length),
                      ),
                    ],
                  ],
                ),
              ),
              Positioned.fill(
                child: Semantics(
                  label: widget.label,
                  child: TextField(
                    key: const ValueKey('code'),
                    controller: widget.controller,
                    focusNode: _focus,
                    autofocus: true,
                    expands: true,
                    maxLines: null,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: const [CodeInputFormatter(DdStickerCodeField.length)],
                    showCursor: false,
                    style: DdSticker.digit.copyWith(color: Colors.transparent),
                    decoration: DdSticker.fieldDecoration(),
                    contextMenuBuilder: _pasteMenu,
                    onTap: _tapped,
                    onChanged: _changed,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Keeps the digits of what's typed or pasted, up to [length], so "XO – 123 456" works too. Pasting a whole code
/// replaces what was there.
class CodeInputFormatter extends TextInputFormatter {
  const CodeInputFormatter(this.length);

  final int length;

  static final _notDigits = RegExp(r'\D');

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = newValue.text.replaceAll(_notDigits, '');
    final before = oldValue.text;
    if (digits.length >= before.length + length && digits.startsWith(before)) digits = digits.substring(before.length);
    digits = digits.substring(0, math.min(digits.length, length));
    return TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(offset: digits.length),
    );
  }
}

/// "XO" as a small tilted sticker, the way every code starts.
class _Prefix extends StatelessWidget {
  const _Prefix();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: DdSticker.codePrefixWidth,
    height: DdSticker.fieldHeight,
    child: Transform.rotate(
      angle: DdSticker.codePrefixTilt * math.pi / 180,
      // Shrinks with large text instead of pushing the boxes away.
      child: const FittedBox(
        fit: BoxFit.scaleDown,
        child: DdStickerText(
          'XO',
          style: DdSticker.codePrefix,
          edge: 9,
          shadowEdge: 11,
          line: 1.4,
          shadow: DdSticker.codePrefixShadow,
        ),
      ),
    ),
  );
}

class _Dash extends StatelessWidget {
  const _Dash();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: DdSpace.s1),
    child: Text(
      '–',
      style: DdSticker.digit.copyWith(color: DdSticker.onBlue),
      textScaler: TextScaler.noScaling,
    ),
  );
}

class _Box extends StatelessWidget {
  const _Box({required this.text, required this.cursor});

  final String text;
  final bool cursor;

  @override
  Widget build(BuildContext context) => Container(
    height: DdSticker.fieldHeight,
    alignment: Alignment.center,
    decoration: DdSticker.box(radius: DdSticker.digitRadius, shadow: DdSticker.smallShadowOffset),
    child: cursor
        ? const _Cursor()
        // Shrinks with large text instead of spilling out of its box.
        : FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(text, style: DdSticker.digit),
          ),
  );
}

/// The pink cursor of the design. It stays on, so it doesn't need a timer.
class _Cursor extends StatelessWidget {
  const _Cursor();

  @override
  Widget build(BuildContext context) => const SizedBox(
    key: ValueKey('codeCursor'),
    width: DdSticker.cursorWidth,
    height: DdSticker.cursorHeight,
    child: ColoredBox(color: DdSticker.pink),
  );
}
