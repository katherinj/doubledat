import 'package:material_ui/material_ui.dart';

import '../../theme/dd_spacing.dart';
import '../../theme/dd_sticker.dart';

/// A full-width row to pick: yellow with a check when chosen. One of several ([single]) or any number.
class DdStickerChoice extends StatelessWidget {
  const DdStickerChoice({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.detail,
    this.single = true,
  });

  final String label;
  final String? detail;
  final bool selected;
  final bool single;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    inMutuallyExclusiveGroup: single,
    enabled: true,
    checked: selected,
    label: [label, ?detail].join(', '),
    excludeSemantics: true,
    onTap: onTap,
    child: _Tappable(
      onTap: onTap,
      builder: (focused) => Container(
        constraints: const BoxConstraints(minHeight: DdSize.buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: DdSpace.s4, vertical: DdSpace.s2),
        decoration: DdSticker.box(color: selected ? DdSticker.selected : DdSticker.cream, focused: focused),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: DdSticker.choice),
                  if (detail case final detail?) Text(detail, style: DdSticker.small),
                ],
              ),
            ),
            const SizedBox(width: DdSpace.s3),
            Container(
              width: DdSticker.mark,
              height: DdSticker.mark,
              decoration: BoxDecoration(
                color: selected ? DdSticker.ink : DdSticker.onBlue,
                border: Border.all(color: DdSticker.ink, width: DdSticker.borderWidth),
                borderRadius: BorderRadius.circular(single || selected ? DdSticker.mark : DdSticker.checkRadius),
              ),
              child: selected ? const FittedBox(child: Icon(Icons.check, color: DdSticker.selected)) : null,
            ),
          ],
        ),
      ),
    ),
  );
}

/// A small pill to pick, yellow when chosen. The tap area is at least 44 tall.
class DdStickerChip extends StatelessWidget {
  const DdStickerChip({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;

  /// Null when it can't be picked right now: it's dimmed.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    enabled: onTap != null,
    child: _Tappable(
      onTap: onTap,
      builder: (focused) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: DdSize.minTouch),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Container(
            constraints: const BoxConstraints(minHeight: DdSticker.chipHeight),
            padding: const EdgeInsets.symmetric(horizontal: DdSpace.s3, vertical: DdSpace.s1 + 2),
            decoration: DdSticker.box(
              color: switch ((selected, onTap)) {
                (true, _) => DdSticker.selected,
                (_, null) => DdSticker.dimmed,
                _ => DdSticker.cream,
              },
              radius: DdRadius.pill,
              border: DdSticker.thinBorder,
              shadow: DdSticker.smallShadowOffset,
              focused: focused,
            ),
            child: Text(label, style: DdSticker.chip),
          ),
        ),
      ),
    ),
  );
}

/// A checkbox with its label, on the sticker blue.
class DdStickerCheckbox extends StatelessWidget {
  const DdStickerCheckbox({super.key, required this.label, required this.value, required this.onChanged});

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    enabled: true,
    checked: value,
    child: _Tappable(
      onTap: () => onChanged(!value),
      builder: (focused) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: DdSize.minTouch),
        child: Row(
          children: [
            Container(
              width: DdSticker.checkbox,
              height: DdSticker.checkbox,
              decoration: DdSticker.box(
                color: value ? DdSticker.selected : DdSticker.cream,
                radius: DdSticker.checkRadius,
                border: DdSticker.thinBorder,
                shadow: Offset.zero,
                focused: focused,
              ),
              child: value ? const FittedBox(child: Icon(Icons.check, color: DdSticker.ink)) : null,
            ),
            const SizedBox(width: DdSpace.s3),
            Expanded(child: Text(label, style: DdSticker.label)),
          ],
        ),
      ),
    ),
  );
}

/// An underlined text button on the sticker blue.
class DdStickerLink extends StatelessWidget {
  const DdStickerLink({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: DdSticker.onBlue,
      disabledForegroundColor: DdSticker.note.color,
      textStyle: DdSticker.label.copyWith(decoration: onPressed == null ? null : TextDecoration.underline),
    ),
    child: Text(label, textAlign: TextAlign.center),
  );
}

/// Taps without a ripple; tells [builder] when the keyboard focus is on it.
class _Tappable extends StatefulWidget {
  const _Tappable({required this.onTap, required this.builder});

  final VoidCallback? onTap;
  final Widget Function(bool focused) builder;

  @override
  State<_Tappable> createState() => _TappableState();
}

class _TappableState extends State<_Tappable> {
  var _focused = false;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: InkWell(
      onTap: widget.onTap,
      onFocusChange: (focused) => setState(() => _focused = focused),
      splashFactory: NoSplash.splashFactory,
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      child: widget.builder(_focused),
    ),
  );
}
