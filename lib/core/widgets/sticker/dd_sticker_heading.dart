import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/dd_sticker.dart';
import 'dd_sticker_text.dart';

/// A tilted screen title in the logo's look.
class DdStickerHeading extends StatelessWidget {
  const DdStickerHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    label: text,
    excludeSemantics: true,
    child: Transform.rotate(
      angle: DdSticker.headingTilt * math.pi / 180,
      alignment: Alignment.centerLeft,
      child: DdStickerText(
        text,
        style: DdSticker.heading,
        edge: 13,
        shadowEdge: 17,
        line: 2.2,
        shadow: DdSticker.smallShadowOffset,
      ),
    ),
  );
}
