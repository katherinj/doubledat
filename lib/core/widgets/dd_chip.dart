import 'package:material_ui/material_ui.dart';

import '../theme/dd_colors.dart';
import '../theme/dd_spacing.dart';
import '../theme/dd_typography.dart';

/// Selectable chip (DD-UXD-001 section 9). Before any color is unlocked the selected state
/// uses ink fill with white text. The tap area is at least 44 pt tall.
class DdChip extends StatelessWidget {
  const DdChip({super.key, required this.label, required this.selected, required this.onTap, this.dashed = false});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// "+ Add" style chip: dashed border, muted text.
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    final fill = selected ? DdColors.ink : DdColors.surface;
    final textColor = selected ? DdColors.surface : (dashed ? DdColors.inkMuted : DdColors.ink);
    final borderColor = selected ? DdColors.ink : (dashed ? DdColors.borderDashed : DdColors.border);

    return Semantics(
      button: true,
      selected: dashed ? null : selected,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: DdSize.minTouch),
          child: Center(
            widthFactor: 1,
            child: Container(
              constraints: const BoxConstraints(minHeight: DdSize.chipHeight),
              padding: const EdgeInsets.symmetric(horizontal: DdSpace.s4 - 2, vertical: DdSpace.s1 + 2),
              decoration: ShapeDecoration(
                color: fill,
                shape: StadiumBorder(side: BorderSide(color: borderColor, width: 2)),
              ),
              child: Text(label, style: DdText.label.copyWith(color: textColor)),
            ),
          ),
        ),
      ),
    );
  }
}
