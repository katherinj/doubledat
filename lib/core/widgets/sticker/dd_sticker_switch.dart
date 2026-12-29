import 'package:material_ui/material_ui.dart';

import '../../theme/dd_spacing.dart';
import '../../theme/dd_sticker.dart';

/// What one side of a [DdStickerSwitch] shows, and what screen readers say for it.
typedef SwitchSide = ({String label, String spoken});

/// A small two-way switch on the blue, such as feet or centimeters.
class DdStickerSwitch extends StatelessWidget {
  const DdStickerSwitch({
    super.key,
    required this.first,
    required this.second,
    required this.secondSelected,
    required this.onChanged,
  });

  final SwitchSide first;
  final SwitchSide second;
  final bool secondSelected;

  /// Called with whether the second side is picked now.
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const ShapeDecoration(color: DdSticker.switchTrack, shape: StadiumBorder()),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: _Side(side: first, selected: !secondSelected, onTap: () => onChanged(false)),
        ),
        Flexible(
          child: _Side(side: second, selected: secondSelected, onTap: () => onChanged(true)),
        ),
      ],
    ),
  );
}

class _Side extends StatelessWidget {
  const _Side({required this.side, required this.selected, required this.onTap});

  final SwitchSide side;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    inMutuallyExclusiveGroup: true,
    selected: selected,
    label: side.spoken,
    onTap: onTap,
    excludeSemantics: true,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: DdSticker.switchSide, minHeight: DdSize.minTouch),
        child: Padding(
          padding: const EdgeInsets.all(DdSpace.s1),
          child: DecoratedBox(
            decoration: ShapeDecoration(color: selected ? DdSticker.cream : null, shape: const StadiumBorder()),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: DdSpace.s3, vertical: DdSpace.s2),
              // Shrinks with large text on a small phone.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  side.label,
                  style: DdSticker.rulerLabel.copyWith(color: selected ? DdSticker.ink : DdSticker.onBlue),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
