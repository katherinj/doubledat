import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Which way a swipe went: left passes, right likes.
enum SwipeDirection { pass, like }

/// Lets the Discover card follow the finger and tilt up to 8°; releasing past 30% of the width commits
/// (DD-UXD-001 section 10, Discover swipe). With Reduce Motion the card stays put and doesn't tilt, but a
/// long enough swipe still commits. The buttons below the card are always an alternative.
class SwipeCard extends StatefulWidget {
  const SwipeCard({super.key, required this.child, required this.onSwipe, this.enabled = true});

  final Widget child;
  final ValueChanged<SwipeDirection> onSwipe;
  final bool enabled;

  @override
  State<SwipeCard> createState() => _SwipeCardState();
}

class _SwipeCardState extends State<SwipeCard> with SingleTickerProviderStateMixin {
  static const _maxTilt = 8 * math.pi / 180;
  static const _commitFraction = 0.3;

  late final _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
  double _dx = 0;
  double _releaseDx = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() => _dx = _releaseDx * (1 - Curves.easeOut.transform(_controller.value))));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onUpdate(DragUpdateDetails details) {
    if (!widget.enabled) return;
    _controller.stop();
    setState(() => _dx += details.delta.dx);
  }

  void _onEnd(double width) {
    if (!widget.enabled) return;
    if (_dx.abs() > width * _commitFraction) {
      widget.onSwipe(_dx > 0 ? SwipeDirection.like : SwipeDirection.pass);
      setState(() => _dx = 0);
      return;
    }
    _releaseDx = _dx;
    if (MediaQuery.disableAnimationsOf(context)) {
      setState(() => _dx = 0);
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final shown = reduceMotion ? 0.0 : _dx;
        final tilt = (shown / width).clamp(-1.0, 1.0) * _maxTilt;
        return GestureDetector(
          onHorizontalDragUpdate: _onUpdate,
          onHorizontalDragEnd: (_) => _onEnd(width),
          child: Transform.translate(
            offset: Offset(shown, 0),
            child: Transform.rotate(angle: tilt, child: widget.child),
          ),
        );
      },
    );
  }
}
