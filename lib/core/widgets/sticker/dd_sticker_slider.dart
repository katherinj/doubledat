import 'package:material_ui/material_ui.dart';

import '../../theme/dd_sticker.dart';

/// The sticker slider look: an outlined white track, pink where it's filled, and yellow outlined thumbs.
SliderThemeData ddStickerSliderTheme(BuildContext context) => SliderTheme.of(context).copyWith(
  trackHeight: DdSticker.progressHeight,
  activeTrackColor: DdSticker.pink,
  inactiveTrackColor: DdSticker.onBlue,
  overlayColor: DdSticker.selected.withValues(alpha: 0.4),
  trackShape: const _Track(),
  rangeTrackShape: const _RangeTrack(),
  thumbShape: const _Thumb(),
  rangeThumbShape: const _RangeThumb(),
  tickMarkShape: SliderTickMarkShape.noTickMark,
  rangeTickMarkShape: const _NoRangeTicks(),
  showValueIndicator: ShowValueIndicator.never,
);

void _paintTrack(Canvas canvas, Rect rect, {required double from, required double to}) {
  final radius = Radius.circular(rect.height);
  canvas
    ..drawRRect(RRect.fromRectAndRadius(rect.inflate(DdSticker.thinBorder), radius), Paint()..color = DdSticker.ink)
    ..drawRRect(RRect.fromRectAndRadius(rect, radius), Paint()..color = DdSticker.onBlue)
    ..drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(from, rect.top, to, rect.bottom), radius),
      Paint()..color = DdSticker.pink,
    );
}

void _paintThumb(Canvas canvas, Offset center) {
  const radius = DdSticker.thumb / 2;
  canvas
    ..drawCircle(center + const Offset(2, 2), radius, Paint()..color = DdSticker.ink)
    ..drawCircle(center, radius, Paint()..color = DdSticker.ink)
    ..drawCircle(center, radius - DdSticker.borderWidth, Paint()..color = DdSticker.selected);
}

class _Track extends SliderTrackShape with BaseSliderTrackShape {
  const _Track();

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final rect = getPreferredRect(parentBox: parentBox, offset: offset, sliderTheme: sliderTheme);
    final ltr = textDirection == TextDirection.ltr;
    _paintTrack(context.canvas, rect, from: ltr ? rect.left : thumbCenter.dx, to: ltr ? thumbCenter.dx : rect.right);
  }
}

class _RangeTrack extends RangeSliderTrackShape with BaseRangeSliderTrackShape {
  const _RangeTrack();

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double>? enableAnimation,
    required Offset startThumbCenter,
    required Offset endThumbCenter,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final rect = getPreferredRect(parentBox: parentBox, offset: offset, sliderTheme: sliderTheme);
    final (a, b) = (startThumbCenter.dx, endThumbCenter.dx);
    _paintTrack(context.canvas, rect, from: a < b ? a : b, to: a < b ? b : a);
  }
}

class _Thumb extends SliderComponentShape {
  const _Thumb();

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size.square(DdSticker.thumb);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) => _paintThumb(context.canvas, center);
}

class _RangeThumb extends RangeSliderThumbShape {
  const _RangeThumb();

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size.square(DdSticker.thumb);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    bool isDiscrete = false,
    bool isEnabled = false,
    bool? isOnTop,
    TextDirection? textDirection,
    required SliderThemeData sliderTheme,
    Thumb? thumb,
    bool? isPressed,
  }) => _paintThumb(context.canvas, center);
}

class _NoRangeTicks extends RangeSliderTickMarkShape {
  const _NoRangeTicks();

  @override
  Size getPreferredSize({required SliderThemeData sliderTheme, bool isEnabled = false}) => Size.zero;

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset startThumbCenter,
    required Offset endThumbCenter,
    bool isEnabled = false,
    required TextDirection textDirection,
  }) {}
}
