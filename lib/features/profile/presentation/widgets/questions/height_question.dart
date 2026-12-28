import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/dd_spacing.dart';
import '../../../../../core/theme/dd_sticker.dart';
import '../../../../../core/widgets/sticker/dd_sticker_choice.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../domain/profile.dart';
import '../../../domain/profile_answers.dart';

/// Height on wheels: feet and inches, or centimeters.
class HeightQuestion extends StatefulWidget {
  const HeightQuestion({super.key, required this.answers, required this.update});

  final ProfileAnswers answers;
  final UpdateAnswers update;

  @override
  State<HeightQuestion> createState() => _HeightQuestionState();
}

class _HeightQuestionState extends State<HeightQuestion> {
  var _centimeters = false;

  /// Where the wheels rest until a height is picked.
  static const _start = 168;

  void _set(int cm) => widget.update((a) => a.copyWith(heightCm: cm));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cm = widget.answers.heightCm;
    final inches = cmToInches(cm ?? _start);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: DdSticker.wheelHeight,
          clipBehavior: Clip.antiAlias,
          decoration: DdSticker.box(radius: DdSticker.wheelRadius),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: DdSticker.wheelRow,
                margin: const EdgeInsets.symmetric(horizontal: DdSpace.s4),
                decoration: DdSticker.box(
                  color: DdSticker.selected,
                  radius: DdSticker.bandRadius,
                  border: DdSticker.thinBorder,
                  shadow: Offset.zero,
                ),
              ),
              if (_centimeters)
                _Wheel(
                  key: const ValueKey('cm'),
                  label: l10n.heightCentimeters,
                  first: minHeightCm,
                  last: maxHeightCm,
                  value: cm ?? _start,
                  text: l10n.heightCm,
                  onChanged: _set,
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: _Wheel(
                        key: const ValueKey('feet'),
                        label: l10n.heightFeet,
                        first: minHeightInches ~/ 12,
                        last: maxHeightInches ~/ 12,
                        value: inches ~/ 12,
                        text: l10n.heightFt,
                        onChanged: (feet) => _set(inchesToCm(feet * 12 + inches % 12)),
                      ),
                    ),
                    Expanded(
                      child: _Wheel(
                        key: const ValueKey('inches'),
                        label: l10n.heightInches,
                        first: 0,
                        last: 11,
                        value: inches % 12,
                        text: l10n.heightIn,
                        onChanged: (inch) => _set(inchesToCm(inches ~/ 12 * 12 + inch)),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: DdSpace.s3),
        Text(
          cm == null ? l10n.heightNotSet : l10n.heightValue(inches ~/ 12, inches % 12, cm),
          textAlign: TextAlign.center,
          style: DdSticker.label,
        ),
        DdStickerLink(
          label: _centimeters ? l10n.heightUseFeet : l10n.heightUseCentimeters,
          onPressed: () => setState(() => _centimeters = !_centimeters),
        ),
      ],
    );
  }
}

/// One spinning column. Screen readers get it as one adjustable value.
class _Wheel extends StatefulWidget {
  const _Wheel({
    super.key,
    required this.label,
    required this.first,
    required this.last,
    required this.value,
    required this.text,
    required this.onChanged,
  });

  final String label;
  final int first;
  final int last;
  final int value;
  final String Function(int value) text;
  final ValueChanged<int> onChanged;

  @override
  State<_Wheel> createState() => _WheelState();
}

class _WheelState extends State<_Wheel> {
  late final _scroll = FixedExtentScrollController(initialItem: widget.value - widget.first);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Turns the wheel by one; the wheel then reports the new value.
  VoidCallback? _step(int by) {
    final next = widget.value + by;
    return next < widget.first || next > widget.last ? null : () => _scroll.jumpToItem(next - widget.first);
  }

  String? _textFor(int value) => value < widget.first || value > widget.last ? null : widget.text(value);

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    value: widget.text(widget.value),
    increasedValue: _textFor(widget.value + 1),
    decreasedValue: _textFor(widget.value - 1),
    onIncrease: _step(1),
    onDecrease: _step(-1),
    excludeSemantics: true,
    child: ListWheelScrollView.useDelegate(
      controller: _scroll,
      itemExtent: DdSticker.wheelRow,
      physics: const FixedExtentScrollPhysics(),
      overAndUnderCenterOpacity: 0.4,
      onSelectedItemChanged: (index) => widget.onChanged(widget.first + index),
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: widget.last - widget.first + 1,
        builder: (context, index) => Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(widget.text(widget.first + index), style: DdSticker.wheel),
          ),
        ),
      ),
    ),
  );
}
