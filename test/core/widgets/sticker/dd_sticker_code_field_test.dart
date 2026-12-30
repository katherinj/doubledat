import 'package:double_dat/core/widgets/sticker/code_input_formatter.dart';
import 'package:double_dat/core/widgets/sticker/dd_sticker_code_field.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Stands in for the phone's keyboard: changes the text at the selection the way iOS and Android do.
class _Keyboard {
  _Keyboard(this.tester);

  final WidgetTester tester;

  TextEditingValue get _value => tester.widget<EditableText>(find.byType(EditableText)).controller.value;

  Future<void> _replace(int start, int end, String text) async {
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: _value.text.replaceRange(start, end, text),
        selection: TextSelection.collapsed(offset: start + text.length),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> type(String text) => _replace(_value.selection.start, _value.selection.end, text);

  Future<void> backspace() async {
    final TextEditingValue(:selection) = _value;
    final start = selection.isCollapsed ? selection.start - 1 : selection.start;
    if (start >= 0) await _replace(start, selection.end, '');
  }
}

void main() {
  late TextEditingController controller;
  late List<String> completed;

  Future<_Keyboard> pump(WidgetTester tester, {double textScale = 1}) async {
    controller = TextEditingController();
    addTearDown(controller.dispose);
    completed = [];
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: Scaffold(
            body: Center(
              child: DdStickerCodeField(controller: controller, label: 'Code', onCompleted: completed.add),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return _Keyboard(tester);
  }

  Rect fieldRect(WidgetTester tester) => tester.getRect(find.byKey(const ValueKey('code')));

  Future<void> tapBox(WidgetTester tester, int box) async {
    final rect = fieldRect(tester);
    await tester.tapAt(Offset(rect.left + rect.width * (box - 0.5) / 6, rect.center.dy));
    await tester.pumpAndSettle();
  }

  /// The box with the cursor, counted from 1, or null when no box has it.
  int? cursorBox(WidgetTester tester) {
    final cursor = find.byKey(const ValueKey('codeCursor'));
    if (cursor.evaluate().isEmpty) return null;
    final rect = fieldRect(tester);
    return ((tester.getCenter(cursor).dx - rect.left) / (rect.width / 6)).floor() + 1;
  }

  test('a pasted code keeps its digits, whatever is around them, and replaces what was typed', () {
    String paste(String before, String all) =>
        CodeInputFormatter(6).formatEditUpdate(TextEditingValue(text: before), TextEditingValue(text: all)).text;
    expect(paste('', '482915'), '482915');
    expect(paste('', 'XO – 482 915'), '482915');
    expect(paste('123', '123482915'), '482915');
    expect(paste('123456', '123456XO-482915'), '482915');
    expect(paste('12', '123'), '123');
  });

  testWidgets('holding backspace clears the whole code, box by box', (tester) async {
    final keyboard = await pump(tester);
    await keyboard.type('123456');
    for (final left in ['12345', '1234', '123', '12', '1', '']) {
      await keyboard.backspace();
      expect(controller.text, left);
      expect(cursorBox(tester), left.length + 1);
    }
  });

  testWidgets('deleting a digit in the middle leaves a gap, and typing fills it', (tester) async {
    final keyboard = await pump(tester);
    await keyboard.type('123456');
    await tapBox(tester, 3);
    expect(cursorBox(tester), 3);
    await keyboard.backspace();
    expect(controller.text, '12 456');
    expect(cursorBox(tester), 3);
    await keyboard.type('9');
    expect(controller.text, '129456');
    expect(completed, ['123456', '129456']);
  });

  testWidgets('backspace in an empty middle box moves to the box before and clears it', (tester) async {
    final keyboard = await pump(tester);
    await keyboard.type('123456');
    await tapBox(tester, 3);
    await keyboard.backspace();
    await keyboard.backspace();
    expect(controller.text, '1  456');
    expect(cursorBox(tester), 2);
    await keyboard.backspace();
    await keyboard.backspace();
    expect(controller.text, '   456');
    expect(cursorBox(tester), 1);
  });

  /// What iOS sends for keys pressed before it hears back about the ones before: its own text, without the gaps.
  Future<void> sendQuickly(WidgetTester tester, List<(String, int)> values) async {
    for (final (text, cursor) in values) {
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: cursor),
        ),
      );
    }
    await tester.pumpAndSettle();
  }

  testWidgets('fast backspaces in the middle do not shift the digits after them', (tester) async {
    final keyboard = await pump(tester);
    await keyboard.type('123456');
    await tapBox(tester, 4);
    await sendQuickly(tester, [('12356', 3), ('1256', 2), ('156', 1)]);
    expect(controller.text, '1   56');
    expect(cursorBox(tester), 2);
  });

  testWidgets('iOS selecting a digit before deleting it is not taken for a new code', (tester) async {
    final keyboard = await pump(tester);
    await keyboard.type('123456');
    await tapBox(tester, 4);
    // Recorded on an iPhone simulator: three quick backspaces, where the third first selects the digit.
    await sendQuickly(tester, [('12356', 3), ('12356', 3)]);
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(text: '12356', selection: TextSelection(baseOffset: 2, extentOffset: 3)),
    );
    await sendQuickly(tester, [('1256', 2)]);
    expect(controller.text, '1   56');
    expect(cursorBox(tester), 2);
  });

  testWidgets('fast typing in the middle does not shift the digits after it', (tester) async {
    final keyboard = await pump(tester);
    await keyboard.type('123456');
    await tapBox(tester, 2);
    await sendQuickly(tester, [('193456', 2), ('1983456', 3)]);
    expect(controller.text, '193456');
    expect(completed, ['123456', '193456']);
  });

  testWidgets('filling a gap moves on to the next empty box', (tester) async {
    final keyboard = await pump(tester);
    await keyboard.type('123456');
    await tapBox(tester, 5);
    await keyboard.backspace();
    await tapBox(tester, 2);
    await keyboard.backspace();
    await keyboard.type('7');
    expect(controller.text, '1734 6');
    expect(cursorBox(tester), 5);
    expect(completed, hasLength(1));
  });

  testWidgets('typing in a filled box replaces its digit', (tester) async {
    final keyboard = await pump(tester);
    await keyboard.type('1234');
    await tapBox(tester, 2);
    await keyboard.type('8');
    expect(controller.text, '1834');
    expect(cursorBox(tester), 5);
  });

  testWidgets('a tap past the digits goes to the next empty box', (tester) async {
    final keyboard = await pump(tester);
    await tapBox(tester, 4);
    expect(cursorBox(tester), 1);
    await keyboard.type('12');
    await tapBox(tester, 6);
    expect(cursorBox(tester), 3);
  });

  testWidgets('pasting a whole code in any box replaces everything', (tester) async {
    final keyboard = await pump(tester);
    await keyboard.type('123456');
    await tapBox(tester, 3);
    await keyboard.backspace();
    await keyboard.type('XO – 482 915');
    expect(controller.text, '482915');
    expect(completed.last, '482915');
  });

  testWidgets('another digit after a full code changes and sends nothing', (tester) async {
    final keyboard = await pump(tester);
    await keyboard.type('123456');
    await keyboard.type('7');
    expect(controller.text, '123456');
    expect(completed, hasLength(1));
  });

  testWidgets('arrow keys move one box at a time', (tester) async {
    final keyboard = await pump(tester);
    await keyboard.type('123');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(cursorBox(tester), 3);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(cursorBox(tester), 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(cursorBox(tester), 3);
  });

  testWidgets('it stays tall enough to tap and fits text at 200%', (tester) async {
    final keyboard = await pump(tester, textScale: 2);
    await keyboard.type('123456');
    await tapBox(tester, 2);
    expect(tester.takeException(), isNull);
    expect(fieldRect(tester).height, greaterThanOrEqualTo(44));
    expect(cursorBox(tester), 2);
  });

  testWidgets('screen readers get one labelled field that suggests the emailed code', (tester) async {
    await pump(tester);
    expect(find.bySemanticsLabel('Code'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).autofillHints, [AutofillHints.oneTimeCode]);
  });
}
