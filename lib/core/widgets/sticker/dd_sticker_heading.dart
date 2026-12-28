import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/dd_sticker.dart';

/// A tilted screen title in the logo's look: pink letters with an ink line, a yellow edge and an ink shadow.
class DdStickerHeading extends StatelessWidget {
  const DdStickerHeading(this.text, {super.key});

  final String text;

  static const _edge = 13.0;
  static const _shadowEdge = 17.0;
  static const _line = 2.2;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    label: text,
    excludeSemantics: true,
    child: Transform.rotate(
      angle: DdSticker.headingTilt * math.pi / 180,
      alignment: Alignment.centerLeft,
      child: Padding(
        // Room for the edge, which is drawn outside the letters.
        padding: const EdgeInsets.all(_shadowEdge / 2),
        child: Stack(
          children: [
            Transform.translate(offset: DdSticker.smallShadowOffset, child: _outline(DdSticker.ink, _shadowEdge)),
            _outline(DdSticker.yellow, _edge),
            _outline(DdSticker.ink, _line),
            Text(text, style: DdSticker.heading.copyWith(color: DdSticker.pink)),
          ],
        ),
      ),
    ),
  );

  Widget _outline(Color color, double width) => Text(
    text,
    style: DdSticker.heading.copyWith(
      foreground: Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    ),
  );
}
