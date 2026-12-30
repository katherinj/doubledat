import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/dd_spacing.dart';
import '../../theme/dd_sticker.dart';
import 'code_input_formatter.dart';
import 'dd_sticker_text.dart';

/// Six boxes for a sign-in code after an "XO –" sticker. One invisible text field covers the boxes, so pasting, the
/// keyboard's code suggestion and screen readers all work as usual. The cursor is drawn in the box it's in: the next
/// empty one, or the one that was tapped. [CodeInputFormatter] says what typing and deleting do there.
class DdStickerCodeField extends StatefulWidget {
  const DdStickerCodeField({super.key, required this.controller, required this.label, required this.onCompleted});

  final TextEditingController controller;
  final String label;

  /// Called with the code each time a change leaves all six boxes filled.
  final ValueChanged<String> onCompleted;

  static const length = 6;

  @override
  State<DdStickerCodeField> createState() => _DdStickerCodeFieldState();
}

class _DdStickerCodeFieldState extends State<DdStickerCodeField> {
  final _focus = FocusNode();
  final _boxesKey = GlobalKey();
  final _formatter = CodeInputFormatter(DdStickerCodeField.length);
  TextSelection _selection = const TextSelection.collapsed(offset: 0);

  /// The box under a finger that is down. The hidden text doesn't line up with the boxes, so this decides instead.
  int? _touched;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_refresh);
    widget.controller.addListener(_keepCursorInBox);
  }

  @override
  void didUpdateWidget(DdStickerCodeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller.removeListener(_keepCursorInBox);
    widget.controller.addListener(_keepCursorInBox);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_keepCursorInBox);
    _focus.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  /// The text box moves its cursor between characters; here it's always in one of the boxes.
  void _keepCursorInBox() {
    final value = widget.controller.value;
    final selection = _boxSelection(value);
    _selection = selection;
    if (value.selection != selection) {
      widget.controller.value = value.copyWith(selection: selection);
    } else {
      _refresh();
    }
  }

  TextSelection _boxSelection(TextEditingValue value) {
    final TextEditingValue(:text, :selection) = value;
    if (_touched case final box?) return CodeInputFormatter.selectBox(box, text);
    if (!selection.isValid) return CodeInputFormatter.selectBox(text.length, text);
    if (selection.end - selection.start == 1) return selection;
    // Several boxes can't have the cursor at once.
    if (!selection.isCollapsed) return CodeInputFormatter.selectBox(_selection.start, text);
    // Moving left from a box first stops at its own left edge.
    final movedLeft = !_selection.isCollapsed && selection.start == _selection.start;
    return CodeInputFormatter.selectBox(movedLeft ? math.max(0, selection.start - 1) : selection.start, text);
  }

  void _touchDown(PointerDownEvent event) {
    final width = _boxesKey.currentContext?.size?.width ?? 0;
    if (width == 0) return;
    final box = event.localPosition.dx * DdStickerCodeField.length ~/ width;
    _touched = box.clamp(0, DdStickerCodeField.length - 1);
  }

  /// After the text box has handled the tap.
  void _touchEnd(PointerEvent _) => scheduleMicrotask(() => _touched = null);

  void _changed(String value) {
    if (CodeInputFormatter.isComplete(value, DdStickerCodeField.length)) widget.onCompleted(value);
  }

  /// Puts the cursor in and, on iOS, offers Paste. On Android that's press and hold, as in its other text boxes.
  void _tapped() {
    if (_touched != null) _keepCursorInBox();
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
            key: _boxesKey,
            children: [
              ExcludeSemantics(
                child: Row(
                  children: [
                    for (var i = 0; i < DdStickerCodeField.length; i++) ...[
                      if (i > 0) const SizedBox(width: DdSpace.s2 - 2),
                      Expanded(
                        child: _Box(
                          text: i < text.length ? text[i].trim() : '',
                          cursor: _focus.hasFocus && i == _selection.start,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Positioned.fill(child: _field()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _field() => Listener(
    onPointerDown: _touchDown,
    onPointerUp: _touchEnd,
    onPointerCancel: _touchEnd,
    child: Semantics(
      label: widget.label,
      // The box with the cursor is selected, but only the drawn cursor should show.
      child: TextSelectionTheme(
        data: const TextSelectionThemeData(selectionColor: Colors.transparent),
        child: TextField(
          key: const ValueKey('code'),
          controller: widget.controller,
          focusNode: _focus,
          autofocus: true,
          expands: true,
          maxLines: null,
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.oneTimeCode],
          inputFormatters: [_formatter],
          showCursor: false,
          selectionControls: _noHandles,
          style: DdSticker.digit.copyWith(color: Colors.transparent),
          decoration: DdSticker.fieldDecoration(),
          contextMenuBuilder: _pasteMenu,
          onTap: _tapped,
          onChanged: _changed,
        ),
      ),
    ),
  );
}

/// Leaves out the drag handles but keeps the Paste menu, which needs the mixin.
class _NoHandles extends EmptyTextSelectionControls with TextSelectionHandleControls {}

final _noHandles = _NoHandles();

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
    // Shrinks with large text instead of spilling out of its box.
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (text.isNotEmpty) Text(text, style: DdSticker.digit),
          if (text.isNotEmpty && cursor) const SizedBox(width: DdSpace.s1),
          if (cursor) const _Cursor(),
        ],
      ),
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
