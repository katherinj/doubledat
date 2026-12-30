import 'dart:math' as math;

import 'package:flutter/services.dart';

/// What typing, deleting and pasting do to the code boxes.
///
/// The text holds one character per box: a digit, or [gap] for an empty box with digits after it. Gaps at the end are
/// left out. The selection says which box has the cursor: that box's character is selected, or, when it's the next
/// empty box after everything, the cursor is at the end. So a digit replaces its box's character, and backspace
/// clears it.
class CodeInputFormatter extends TextInputFormatter {
  CodeInputFormatter(this.length);

  final int length;

  static const gap = ' ';
  static final _notDigits = RegExp(r'\D');

  static bool isComplete(String text, int length) => text.length == length && !text.contains(gap);

  /// The selection that puts the cursor in [box], counted from 0. Past the end of [text] it's the next empty box, so
  /// a tap in the middle of an empty code still starts at the first box.
  static TextSelection selectBox(int box, String text) => box >= text.length
      ? TextSelection.collapsed(offset: text.length)
      : TextSelection(baseOffset: box, extentOffset: box + 1);

  /// What the keyboard last sent. It can press on before it hears what became of that.
  TextEditingValue? _sent;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final sent = _sent;
    _sent = newValue;
    var typed = _typed(oldValue, newValue.text);
    if (typed == null && sent != null) {
      // Nothing typed yet: iOS selects a digit before it deletes it.
      if (newValue.text == sent.text) return oldValue;
      typed = _typed(sent, newValue.text);
    }
    return switch (typed) {
      null => _insert(TextEditingValue.empty, newValue.text.replaceAll(_notDigits, '')),
      '' => _clear(oldValue),
      _ => _insert(oldValue, typed.replaceAll(_notDigits, '')),
    };
  }

  /// What was typed or pasted at the cursor of [from] to get [text]: empty for a backspace, null when it was
  /// something else, such as a filled-in code that replaced everything.
  String? _typed(TextEditingValue from, String text) {
    final (start, end) = _selected(from);
    final before = from.text.substring(0, start);
    final after = from.text.substring(end);
    if (start == end && start > 0 && text == before.substring(0, start - 1) + after) return '';
    final fits = text.length >= before.length + after.length && text.startsWith(before) && text.endsWith(after);
    if (!fits || text == from.text) return null;
    return text.substring(start, text.length - after.length);
  }

  (int, int) _selected(TextEditingValue value) {
    final TextEditingValue(:text, :selection) = value;
    return selection.isValid ? (selection.start, selection.end) : (text.length, text.length);
  }

  TextEditingValue _insert(TextEditingValue oldValue, String digits) {
    final (start, _) = _selected(oldValue);
    if (digits.length >= length) {
      return TextEditingValue(
        text: digits.substring(0, length),
        selection: TextSelection.collapsed(offset: length),
      );
    }
    // Not a digit, or every box is full and none is selected.
    if (digits.isEmpty || start >= length) return oldValue;
    final end = math.min(start + digits.length, length);
    final boxes = _boxes(oldValue.text)..setRange(start, end, digits.split(''));
    var next = boxes.indexOf(gap, end);
    if (next < 0) next = boxes.indexOf(gap);
    return _value(boxes, next < 0 ? length : next);
  }

  /// Empties the box with the cursor, or the box before it when that one is empty already.
  TextEditingValue _clear(TextEditingValue oldValue) {
    final (start, end) = _selected(oldValue);
    final boxes = _boxes(oldValue.text);
    final wasEmpty = start == end || (end - start == 1 && boxes[start] == gap);
    final from = wasEmpty && start > 0 ? start - 1 : start;
    boxes.fillRange(from, end, gap);
    return _value(boxes, from);
  }

  List<String> _boxes(String text) => text.padRight(length, gap).split('');

  TextEditingValue _value(List<String> boxes, int cursorBox) {
    final text = boxes.join().trimRight();
    return TextEditingValue(text: text, selection: selectBox(cursorBox, text));
  }
}
