import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_motion.dart';
import '../../../../core/theme/dd_sticker.dart';
import '../../../../core/widgets/sticker/dd_sticker_sparkle.dart';

typedef _Sparkle = ({
  double left,
  double top,
  double size,
  Color color,
  double degrees,

  /// Whole twinkles in each [DdMotion.sparkles] loop, so the loop has no visible seam.
  int twinkles,

  /// Where in its twinkle it starts, from 0 to 1, so they don't move together.
  double start,
});

/// The four sparkles behind the Welcome content, placed as shares of the screen so they spread on any size.
/// Each one twinkles and drifts very slightly at its own slow pace; with Reduce Motion on they hold still.
class WelcomeSparkles extends StatefulWidget {
  const WelcomeSparkles({super.key});

  @override
  State<WelcomeSparkles> createState() => _WelcomeSparklesState();
}

class _WelcomeSparklesState extends State<WelcomeSparkles> with SingleTickerProviderStateMixin {
  late final _loop = AnimationController(vsync: this, duration: DdMotion.sparkles);

  /// The design's artboard, which the positions below are measured on.
  static const _artboard = Size(390, 844);

  static const List<_Sparkle> _sparkles = [
    (left: 30, top: 78, size: 28, color: DdSticker.yellow, degrees: 0, twinkles: 10, start: 0.75),
    (left: 334, top: 104, size: 20, color: DdSticker.cream, degrees: 20, twinkles: 9, start: 0.125),
    (left: 40, top: 356, size: 18, color: DdSticker.cream, degrees: 0, twinkles: 8, start: 0.42),
    (left: 332, top: 548, size: 24, color: DdSticker.yellow, degrees: -10, twinkles: 9, start: 0.375),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _loop.stop();
    } else if (!_loop.isAnimating) {
      _loop.repeat();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  Widget _moving(_Sparkle sparkle, Widget child) {
    if (!_loop.isAnimating) return child;
    final wave = math.sin(2 * math.pi * (_loop.value * sparkle.twinkles + sparkle.start));
    return Transform.translate(
      offset: Offset(0, -wave * DdMotion.sparkleDrift),
      child: Transform.scale(scale: 1 + wave * DdMotion.sparkleGrow, child: child),
    );
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: LayoutBuilder(
      builder: (context, constraints) => Stack(
        children: [
          for (final s in _sparkles)
            Positioned(
              left: s.left / _artboard.width * constraints.maxWidth,
              top: s.top / _artboard.height * constraints.maxHeight,
              child: AnimatedBuilder(
                animation: _loop,
                builder: (_, child) => _moving(s, child ?? const SizedBox.shrink()),
                child: DdStickerSparkle(size: s.size, color: s.color, degrees: s.degrees),
              ),
            ),
        ],
      ),
    ),
  );
}
