import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../l10n/app_localizations.dart';

/// Age range slider, 18–99, value shown top-right (DD-UXD-001 section 9, Slider).
class AgeRangeField extends StatelessWidget {
  const AgeRangeField({super.key, required this.values, required this.onChanged});

  final RangeValues values;
  final ValueChanged<RangeValues> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final min = values.start.round();
    final max = values.end.round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(header: true, child: Text(l10n.profileAgeRange, style: DdText.label)),
            ),
            Text(l10n.profileAgeRangeValue(min, max), style: DdText.label),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 8,
            activeTrackColor: DdColors.blue,
            inactiveTrackColor: DdColors.border,
            thumbColor: DdColors.surface,
            overlayColor: DdColors.blueSoft,
          ),
          child: RangeSlider(
            values: values,
            min: 18,
            max: 99,
            divisions: 81,
            labels: RangeLabels('$min', '$max'),
            semanticFormatterCallback: (value) => '${value.round()}',
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
