import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/dd_sticker.dart';

/// A four-point sparkle with an ink outline. Decoration only, so screen readers skip it.
class DdStickerSparkle extends StatelessWidget {
  const DdStickerSparkle({super.key, required this.size, required this.color, this.degrees = 0});

  final double size;
  final Color color;
  final double degrees;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Transform.rotate(
      angle: degrees * math.pi / 180,
      child: CustomPaint(size: Size.square(size), painter: _SparklePainter(color)),
    ),
  );
}

class _SparklePainter extends CustomPainter {
  const _SparklePainter(this.color);

  final Color color;

  static const _viewSize = 24.0;
  static const _outline = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, -10)
      ..quadraticBezierTo(0, 0, 10, 0)
      ..quadraticBezierTo(0, 0, 0, 10)
      ..quadraticBezierTo(0, 0, -10, 0)
      ..quadraticBezierTo(0, 0, 0, -10)
      ..close();
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(size.width / _viewSize)
      ..drawPath(path, Paint()..color = color)
      ..drawPath(
        path,
        Paint()
          ..color = DdSticker.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = _outline
          ..strokeJoin = StrokeJoin.round,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_SparklePainter oldDelegate) => oldDelegate.color != color;
}
