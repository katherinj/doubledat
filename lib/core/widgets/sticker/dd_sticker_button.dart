import 'package:material_ui/material_ui.dart';

import '../../theme/dd_spacing.dart';
import '../../theme/dd_sticker.dart';

/// Full-width sticker button: thick ink outline and a hard shadow it sinks into while pressed.
class DdStickerButton extends StatefulWidget {
  /// The main action on a screen, in pink.
  const DdStickerButton.primary({super.key, required this.label, required this.onPressed}) : color = DdSticker.pink;

  /// The second choice, in cream.
  const DdStickerButton.secondary({super.key, required this.label, required this.onPressed}) : color = DdSticker.cream;

  final String label;
  final VoidCallback onPressed;
  final Color color;

  @override
  State<DdStickerButton> createState() => _DdStickerButtonState();
}

class _DdStickerButtonState extends State<DdStickerButton> {
  var _pressed = false;
  var _focused = false;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: widget.onPressed,
        onHighlightChanged: (pressed) => setState(() => _pressed = pressed),
        onFocusChange: (focused) => setState(() => _focused = focused),
        // The press and focus looks below replace the usual ripple.
        splashFactory: NoSplash.splashFactory,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        child: Transform.translate(
          offset: _pressed ? DdSticker.pressShift : Offset.zero,
          child: Container(
            constraints: const BoxConstraints(minHeight: DdSize.buttonHeight),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: DdSpace.s4, vertical: DdSpace.s2),
            decoration: BoxDecoration(
              color: widget.color,
              border: Border.all(color: DdSticker.ink, width: DdSticker.borderWidth),
              borderRadius: BorderRadius.circular(DdSticker.buttonRadius),
              boxShadow: [
                if (_focused) const BoxShadow(color: DdSticker.onBlue, spreadRadius: DdSticker.borderWidth),
                BoxShadow(
                  color: DdSticker.ink,
                  offset: _pressed ? DdSticker.pressedShadowOffset : DdSticker.shadowOffset,
                ),
              ],
            ),
            child: Text(widget.label, style: DdSticker.button, textAlign: TextAlign.center),
          ),
        ),
      ),
    ),
  );
}
