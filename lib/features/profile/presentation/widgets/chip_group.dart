import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../core/widgets/dd_chip.dart';

/// A labeled, wrapping group of selectable chips plus an optional "+ Add" chip.
class ChipGroup extends StatelessWidget {
  const ChipGroup({
    super.key,
    required this.label,
    required this.options,
    required this.isSelected,
    required this.onToggle,
    this.addLabel,
    this.onAdd,
  });

  final String label;

  /// Value and display text for each chip.
  final List<(String value, String text)> options;
  final bool Function(String value) isSelected;
  final ValueChanged<String> onToggle;
  final String? addLabel;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final add = addLabel;
    final onAddTap = onAdd;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(label, style: DdText.label)),
        const SizedBox(height: DdSpace.s1),
        Wrap(
          spacing: DdSpace.s2,
          children: [
            for (final (value, text) in options)
              DdChip(label: text, selected: isSelected(value), onTap: () => onToggle(value)),
            if (add != null && onAddTap != null) DdChip(label: add, selected: false, dashed: true, onTap: onAddTap),
          ],
        ),
      ],
    );
  }
}
