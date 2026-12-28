import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../theme/dd_sticker.dart';
import 'logo_path_parser.dart';
import 'logo_paths.dart';

/// The "double dat" bubble sticker: pink letters, yellow outline and ink shadow, tilted 8° left.
class DdStickerLogo extends StatelessWidget {
  const DdStickerLogo({super.key, required this.width});

  final double width;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: AppLocalizations.of(context).appName,
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size(width, width * _LogoPainter.viewHeight / _LogoPainter.viewWidth),
        painter: const _LogoPainter(),
      ),
    ),
  );
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  /// The part of the artwork's 200-unit space the logo fills.
  static const viewWidth = 200.0;
  static const viewHeight = 156.0;
  static const _viewTop = 22.0;

  static const _tilt = -8 * math.pi / 180;
  static const _center = Offset(100, 100);
  static const _shadowShift = Offset(4, 4);
  static const _shadowStroke = 22.0;
  static const _outlineStroke = 18.0;
  static const _letterStroke = 4.0;

  static final _words = [
    (letters: parseLogoPath(logoDouble), solid: parseLogoPath(logoDoubleSolid)),
    (letters: parseLogoPath(logoDat), solid: parseLogoPath(logoDatSolid)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint();
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;

    void draw(Path path, {required Color color, required Color outline, required double width}) => canvas
      ..drawPath(
        path,
        stroke
          ..color = outline
          ..strokeWidth = width,
      )
      ..drawPath(path, fill..color = color);

    canvas
      ..save()
      ..scale(size.width / viewWidth)
      ..translate(_center.dx, _center.dy - _viewTop)
      ..rotate(_tilt)
      ..translate(-_center.dx, -_center.dy);
    // "dat" is drawn as a whole over "double", so its outline overlaps the word above it.
    for (final (:letters, :solid) in _words) {
      draw(solid.shift(_shadowShift), color: DdSticker.ink, outline: DdSticker.ink, width: _shadowStroke);
      draw(solid, color: DdSticker.yellow, outline: DdSticker.yellow, width: _outlineStroke);
      draw(letters, color: DdSticker.pink, outline: DdSticker.ink, width: _letterStroke);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => false;
}
