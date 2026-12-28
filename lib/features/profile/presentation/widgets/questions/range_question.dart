import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/dd_spacing.dart';
import '../../../../../core/theme/dd_sticker.dart';
import '../../../../../core/widgets/sticker/dd_sticker_choice.dart';
import '../../../../../core/widgets/sticker/dd_sticker_slider.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../location/domain/discovery_settings.dart';
import '../../../domain/profile_answers.dart';

/// Age range and how far to look. Edit profile leaves the distance out: it has its own row on Me.
class RangeQuestion extends StatelessWidget {
  const RangeQuestion({super.key, required this.answers, required this.update, this.showDistance = true});

  final ProfileAnswers answers;
  final UpdateAnswers update;
  final bool showDistance;

  static const _youngest = 18;
  static const _oldest = 99;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SliderTheme(
      data: ddStickerSliderTheme(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Card(
            title: l10n.profileAgeRange,
            value: l10n.profileAgeRangeValue(answers.ageMin, answers.ageMax),
            slider: RangeSlider(
              values: RangeValues(answers.ageMin.toDouble(), answers.ageMax.toDouble()),
              min: _youngest.toDouble(),
              max: _oldest.toDouble(),
              divisions: _oldest - _youngest,
              semanticFormatterCallback: (age) => l10n.rangeAge(age.round()),
              onChanged: (ages) => update((a) => a.copyWith(ageMin: ages.start.round(), ageMax: ages.end.round())),
            ),
          ),
          if (showDistance) ...[
            const SizedBox(height: DdSpace.s4),
            _Card(
              title: l10n.rangeDistance,
              value: l10n.rangeMiles(answers.maxDistanceMiles),
              slider: Slider(
                value: distanceChoices.indexOf(answers.maxDistanceMiles).toDouble(),
                max: distanceChoices.length - 1,
                divisions: distanceChoices.length - 1,
                semanticFormatterCallback: (i) => l10n.rangeMiles(distanceChoices[i.round()]),
                onChanged: (i) => update((a) => a.copyWith(maxDistanceMiles: distanceChoices[i.round()])),
              ),
            ),
          ],
          const SizedBox(height: DdSpace.s3),
          DdStickerCheckbox(
            label: l10n.rangeLookFarther,
            value: answers.lookFarther,
            onChanged: (look) => update((a) => a.copyWith(lookFarther: look)),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.value, required this.slider});

  final String title;
  final String value;
  final Widget slider;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(DdSpace.s4, DdSpace.s3, DdSpace.s4, DdSpace.s2),
    decoration: DdSticker.box(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: DdSpace.s3,
          children: [
            Text(title, style: DdSticker.label.copyWith(color: DdSticker.ink)),
            Text(value, style: DdSticker.choice),
          ],
        ),
        slider,
      ],
    ),
  );
}
