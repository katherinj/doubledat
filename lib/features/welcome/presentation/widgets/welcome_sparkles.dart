import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_sticker.dart';
import '../../../../core/widgets/sticker/dd_sticker_sparkle.dart';

/// The four sparkles behind the Welcome content, placed as shares of the screen so they spread on any size.
class WelcomeSparkles extends StatelessWidget {
  const WelcomeSparkles({super.key});

  /// The design's artboard, which the positions below are measured on.
  static const _artboard = Size(390, 844);

  static const _sparkles = [
    (left: 30.0, top: 78.0, size: 28.0, color: DdSticker.yellow, degrees: 0.0),
    (left: 334.0, top: 104.0, size: 20.0, color: DdSticker.cream, degrees: 20.0),
    (left: 40.0, top: 356.0, size: 18.0, color: DdSticker.cream, degrees: 0.0),
    (left: 332.0, top: 596.0, size: 24.0, color: DdSticker.yellow, degrees: -10.0),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Stack(
      children: [
        for (final s in _sparkles)
          Positioned(
            left: s.left / _artboard.width * constraints.maxWidth,
            top: s.top / _artboard.height * constraints.maxHeight,
            child: DdStickerSparkle(size: s.size, color: s.color, degrees: s.degrees),
          ),
      ],
    ),
  );
}
