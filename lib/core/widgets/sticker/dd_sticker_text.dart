import 'package:material_ui/material_ui.dart';

import '../../theme/dd_sticker.dart';

/// Letters in the logo's look: pink with an ink line, a yellow edge and an ink shadow. Leaves room for the edge, which
/// is drawn outside the letters.
class DdStickerText extends StatelessWidget {
  const DdStickerText(
    this.text, {
    super.key,
    required this.style,
    required this.edge,
    required this.shadowEdge,
    required this.line,
    required this.shadow,
  });

  final String text;
  final TextStyle style;

  /// Widths of the yellow edge, the shadow behind it and the line around the letters.
  final double edge;
  final double shadowEdge;
  final double line;
  final Offset shadow;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.all(shadowEdge / 2),
    child: Stack(
      children: [
        Transform.translate(offset: shadow, child: _outline(DdSticker.ink, shadowEdge)),
        _outline(DdSticker.yellow, edge),
        _outline(DdSticker.ink, line),
        Text(text, style: style.copyWith(color: DdSticker.pink)),
      ],
    ),
  );

  Widget _outline(Color color, double width) => Text(
    text,
    style: style.copyWith(
      foreground: Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    ),
  );
}
