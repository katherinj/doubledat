import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/dd_spacing.dart';
import '../../../../../core/theme/dd_sticker.dart';
import '../../../../../core/widgets/sticker/dd_sticker_ruler.dart';
import '../../../../../core/widgets/sticker/dd_sticker_switch.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../domain/profile.dart';
import '../../../domain/profile_answers.dart';

/// Height on a ruler that slides sideways, in feet and inches or centimeters, with the picked height in big numbers.
class HeightQuestion extends StatefulWidget {
  const HeightQuestion({super.key, required this.answers, required this.update});

  final ProfileAnswers answers;
  final UpdateAnswers update;

  @override
  State<HeightQuestion> createState() => _HeightQuestionState();
}

class _HeightQuestionState extends State<HeightQuestion> {
  var _centimeters = false;

  /// Where the ruler rests until a height is picked.
  static const _start = 168;

  void _set(int cm) => widget.update((a) => a.copyWith(heightCm: cm));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final picked = widget.answers.heightCm;
    final cm = picked ?? _start;
    final inches = cmToInches(cm);
    String marks(int inches) => l10n.heightMarks(inches ~/ 12, inches % 12);
    String words(int inches) => l10n.heightWords(inches ~/ 12, inches % 12);
    final other = _centimeters ? words(inches) : l10n.heightCm(cm);
    return Column(
      children: [
        // The ruler reads the height out.
        ExcludeSemantics(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              _centimeters ? l10n.heightCm(cm) : marks(inches),
              style: DdSticker.bigNumber,
              // Keeps the ruler in place when the units change: the ′ mark can come from a taller font.
              strutStyle: StrutStyle.fromTextStyle(DdSticker.bigNumber, forceStrutHeight: true),
            ),
          ),
        ),
        Text(picked == null ? l10n.heightNotSet : other, style: DdSticker.label),
        const SizedBox(height: DdSpace.s4),
        if (_centimeters)
          DdStickerRuler(
            key: const ValueKey('cm'),
            label: l10n.editHeight,
            first: minHeightCm,
            last: maxHeightCm,
            value: cm,
            labelEvery: 10,
            text: l10n.heightCm,
            onChanged: _set,
          )
        else
          DdStickerRuler(
            key: const ValueKey('inches'),
            label: l10n.editHeight,
            first: minHeightInches,
            last: maxHeightInches,
            value: inches,
            labelEvery: 12,
            text: words,
            mark: marks,
            onChanged: (inches) => _set(inchesToCm(inches)),
          ),
        const SizedBox(height: DdSpace.s4),
        DdStickerSwitch(
          first: (label: l10n.heightUnitFeet, spoken: l10n.heightUseFeet),
          second: (label: l10n.heightUnitCm, spoken: l10n.heightUseCentimeters),
          secondSelected: _centimeters,
          onChanged: (centimeters) => setState(() => _centimeters = centimeters),
        ),
      ],
    );
  }
}
