import 'package:material_ui/material_ui.dart';

import '../../theme/dd_spacing.dart';
import '../../theme/dd_sticker.dart';

/// Full-width sticker button: thick ink outline and a hard shadow it sinks into while pressed.
class DdStickerButton extends StatefulWidget {
  /// The main action on a screen, in pink. While [loading] it shows a spinner and can't be tapped.
  const DdStickerButton.primary({super.key, required this.label, required this.onPressed, this.loading = false})
    : color = DdSticker.pink,
      textColor = DdSticker.onBlue,
      icon = null;

  /// The second choice, in cream.
  const DdStickerButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
  }) : color = DdSticker.cream,
       textColor = DdSticker.ink;

  final String label;
  final VoidCallback onPressed;
  final bool loading;
  final IconData? icon;
  final Color color;
  final Color textColor;

  @override
  State<DdStickerButton> createState() => _DdStickerButtonState();
}

class _DdStickerButtonState extends State<DdStickerButton> {
  var _pressed = false;
  var _focused = false;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: !widget.loading,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: widget.loading ? null : widget.onPressed,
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
            decoration: DdSticker.box(
              color: widget.color,
              shadow: _pressed ? DdSticker.pressedShadowOffset : DdSticker.shadowOffset,
              focused: _focused,
            ),
            child: widget.loading ? _spinner() : _label(),
          ),
        ),
      ),
    ),
  );

  Widget _spinner() => Semantics(
    label: widget.label,
    child: SizedBox.square(
      dimension: DdSticker.mark,
      child: CircularProgressIndicator(strokeWidth: DdSticker.borderWidth, color: widget.textColor),
    ),
  );

  Widget _label() {
    final text = Text(
      widget.label,
      style: DdSticker.button.copyWith(color: widget.textColor),
      textAlign: TextAlign.center,
    );
    final icon = widget.icon;
    if (icon == null) return text;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: DdSticker.pink),
        const SizedBox(width: DdSpace.s2),
        Flexible(child: text),
      ],
    );
  }
}
