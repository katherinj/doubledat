import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/dd_spacing.dart';
import '../../theme/dd_sticker.dart';

/// Six boxes for a sign-in code after "XO –". One invisible text field covers them, so pasting, the keyboard's
/// code suggestion and screen readers all work as usual.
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
  var _focused = false;

  void _changed(String value) {
    if (value.length == DdStickerCodeField.length) widget.onCompleted(value);
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      ExcludeSemantics(
        child: ValueListenableBuilder(
          valueListenable: widget.controller,
          builder: (context, value, _) => Row(
            children: [
              const Expanded(flex: 3, child: _Box(text: 'XO')),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: DdSpace.s1),
                child: Text('–', style: DdSticker.digit.copyWith(color: DdSticker.onBlue)),
              ),
              for (var i = 0; i < DdStickerCodeField.length; i++) ...[
                if (i > 0) const SizedBox(width: DdSpace.s2 - 2),
                Expanded(
                  flex: 2,
                  child: _Box(
                    text: i < value.text.length ? value.text[i] : '',
                    focused: _focused && i == value.text.length,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      Positioned.fill(
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onFocusChange: (focused) => setState(() => _focused = focused),
          child: Semantics(
            label: widget.label,
            child: TextField(
              key: const ValueKey('code'),
              controller: widget.controller,
              autofocus: true,
              expands: true,
              maxLines: null,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(DdStickerCodeField.length),
              ],
              showCursor: false,
              style: DdSticker.digit.copyWith(color: Colors.transparent),
              decoration: DdSticker.fieldDecoration(),
              onChanged: _changed,
            ),
          ),
        ),
      ),
    ],
  );
}

class _Box extends StatelessWidget {
  const _Box({required this.text, this.focused = false});

  final String text;
  final bool focused;

  @override
  Widget build(BuildContext context) => Container(
    height: DdSticker.fieldHeight,
    alignment: Alignment.center,
    decoration: DdSticker.box(radius: DdSticker.digitRadius, shadow: DdSticker.smallShadowOffset, focused: focused),
    // Shrinks with large text instead of spilling out of its box.
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, style: DdSticker.digit),
    ),
  );
}
