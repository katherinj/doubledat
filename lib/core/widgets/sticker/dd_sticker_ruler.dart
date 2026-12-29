import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/dd_spacing.dart';
import '../../theme/dd_sticker.dart';

/// A ruler that slides sideways under a pink needle, one tick per whole number. Screen readers get it as one
/// adjustable value.
class DdStickerRuler extends StatefulWidget {
  const DdStickerRuler({
    super.key,
    required this.label,
    required this.first,
    required this.last,
    required this.value,
    required this.labelEvery,
    required this.text,
    this.mark,
    required this.onChanged,
  });

  final String label;
  final int first;
  final int last;
  final int value;

  /// Multiples of this get a taller tick with its number below.
  final int labelEvery;

  /// How a value is read out, and shown under its tick unless [mark] is given.
  final String Function(int value) text;
  final String Function(int value)? mark;
  final ValueChanged<int> onChanged;

  @override
  State<DdStickerRuler> createState() => _DdStickerRulerState();
}

class _DdStickerRulerState extends State<DdStickerRuler> {
  late final _scroll = FixedExtentScrollController(initialItem: widget.value - widget.first);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _changed(int index) {
    HapticFeedback.selectionClick();
    widget.onChanged(widget.first + index);
  }

  bool _has(int value) => value >= widget.first && value <= widget.last;

  /// Moves the ruler by one; the ruler then reports the new value.
  VoidCallback? _step(int by) {
    final next = widget.value + by;
    return _has(next) ? () => _scroll.jumpToItem(next - widget.first) : null;
  }

  String? _textFor(int value) => _has(value) ? widget.text(value) : null;

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    value: widget.text(widget.value),
    increasedValue: _textFor(widget.value + 1),
    decreasedValue: _textFor(widget.value - 1),
    onIncrease: _step(1),
    onDecrease: _step(-1),
    excludeSemantics: true,
    child: Container(
      height: DdSticker.rulerHeight,
      clipBehavior: Clip.antiAlias,
      decoration: DdSticker.box(radius: DdSticker.rulerRadius),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          ShaderMask(
            shaderCallback: DdSticker.rulerFade.createShader,
            blendMode: BlendMode.dstIn,
            // A wheel turned on its side and flattened, because wheels already settle on whole items.
            child: RotatedBox(
              quarterTurns: 3,
              child: ListWheelScrollView.useDelegate(
                controller: _scroll,
                itemExtent: DdSticker.rulerGap,
                diameterRatio: 100,
                perspective: 0.0001,
                physics: const FixedExtentScrollPhysics(),
                onSelectedItemChanged: _changed,
                childDelegate: ListWheelChildBuilderDelegate(
                  childCount: widget.last - widget.first + 1,
                  builder: (context, index) {
                    final value = widget.first + index;
                    final labeled = value % widget.labelEvery == 0;
                    return RotatedBox(
                      quarterTurns: 1,
                      child: _Tick(label: labeled ? (widget.mark ?? widget.text)(value) : null),
                    );
                  },
                ),
              ),
            ),
          ),
          const IgnorePointer(
            child: Padding(
              padding: EdgeInsets.only(top: DdSpace.s3),
              child: _Needle(),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Tick extends StatelessWidget {
  const _Tick({required this.label});

  final String? label;

  @override
  Widget build(BuildContext context) => OverflowBox(
    // The number is wider than the space between two ticks.
    maxWidth: DdSticker.rulerLabelWidth,
    alignment: Alignment.topCenter,
    child: Padding(
      padding: const EdgeInsets.only(top: DdSpace.s4),
      child: Column(
        children: [
          Container(
            width: DdSticker.tickWidth,
            height: label == null ? DdSticker.tick : DdSticker.tallTick,
            decoration: BoxDecoration(
              color: label == null ? DdSticker.faintTick : DdSticker.ink,
              borderRadius: BorderRadius.circular(DdSticker.tickWidth),
            ),
          ),
          if (label case final label?)
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label, style: DdSticker.rulerLabel),
              ),
            ),
        ],
      ),
    ),
  );
}

class _Needle extends StatelessWidget {
  const _Needle();

  @override
  Widget build(BuildContext context) => Container(
    width: DdSticker.needleWidth,
    height: DdSticker.needleHeight,
    decoration: BoxDecoration(color: DdSticker.pink, borderRadius: BorderRadius.circular(DdSticker.needleWidth)),
  );
}
