import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../l10n/app_localizations.dart';

/// The six duo colors as round swatches. Colors in [unavailable] are shown faded and can't be
/// picked: a person's duos never share a color (DD-UXD-001 6.2, rule 4).
class ColorSwatches extends StatelessWidget {
  const ColorSwatches({super.key, required this.selected, required this.unavailable, required this.onSelected});

  final String? selected;
  final Set<String> unavailable;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: DdSpace.s3,
      runSpacing: DdSpace.s3,
      children: [
        for (final color in DdAppColors.duoColors)
          Semantics(
            button: true,
            selected: color.key == selected,
            enabled: !unavailable.contains(color.key),
            label: unavailable.contains(color.key) ? l10n.makeDuoColorInUse(color.name) : color.name,
            excludeSemantics: true,
            child: InkWell(
              onTap: unavailable.contains(color.key) ? null : () => onSelected(color.key),
              customBorder: const CircleBorder(),
              child: Opacity(
                opacity: unavailable.contains(color.key) ? 0.35 : 1,
                child: Container(
                  width: DdSize.swatch,
                  height: DdSize.swatch,
                  decoration: BoxDecoration(
                    color: color.color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: color.key == selected ? DdColors.ink : DdColors.surface,
                      width: color.key == selected ? 3 : 2,
                    ),
                    boxShadow: DdElevation.small,
                  ),
                  child: color.key == selected ? const Icon(Icons.check, color: DdColors.ink) : null,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
