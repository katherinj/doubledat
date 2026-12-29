import 'package:material_ui/material_ui.dart';

import '../../theme/dd_motion.dart';
import '../../theme/dd_sticker.dart';

/// The round pink badge with a yellow heart. While [beating], only the heart moves; with Reduce Motion on it
/// holds still.
class DdHeartBadge extends StatefulWidget {
  const DdHeartBadge({super.key, required this.size, required this.beating, this.onBeat});

  final double size;
  final bool beating;

  /// Called after each full beat, or straight away when the heart holds still, so nothing waits for a beat that
  /// won't come.
  final VoidCallback? onBeat;

  @override
  State<DdHeartBadge> createState() => _DdHeartBadgeState();
}

class _DdHeartBadgeState extends State<DdHeartBadge> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: DdMotion.heartbeat)
    ..addStatusListener(_beatEnded);

  /// Two soft pulses, then rest.
  late final Animation<double> _scale = TweenSequence([
    _step(1, 1.1, 12),
    _step(1.1, 0.98, 12),
    _step(0.98, 1.06, 12),
    _step(1.06, 1, 24),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 40),
  ]).animate(_controller);

  static TweenSequenceItem<double> _step(double from, double to, double weight) => TweenSequenceItem(
    tween: Tween(begin: from, end: to).chain(CurveTween(curve: Curves.easeInOut)),
    weight: weight,
  );

  void _beatEnded(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _controller.forward(from: 0);
    widget.onBeat?.call();
  }

  void _update() {
    if (widget.beating && !MediaQuery.disableAnimationsOf(context)) {
      if (!_controller.isAnimating) _controller.forward(from: 0);
    } else {
      _controller
        ..stop()
        ..value = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onBeat?.call();
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(DdHeartBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    _update();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(size: Size.square(widget.size), painter: _BadgePainter(_scale)),
  );
}

class _BadgePainter extends CustomPainter {
  _BadgePainter(this.heartScale) : super(repaint: heartScale);

  final Animation<double> heartScale;

  /// The artwork is drawn in a 512-unit square.
  static const _viewSize = 512.0;
  static const _radius = 205.0;
  static const _center = Offset(256, 256);
  static const _shadowCenter = Offset(268, 268);
  static const _circleOutline = 18.0;
  static const _beatOrigin = Offset(256, 262);
  static const _heartCenter = Offset(256, 250);
  static const _heartScale = 2.9;
  static const _heartOutline = 2.4;

  static final _heart = Path()
    ..moveTo(0, -20)
    ..cubicTo(-14, -38, -42, -32, -42, -8)
    ..cubicTo(-42, 12, -18, 28, 0, 42)
    ..cubicTo(18, 28, 42, 12, 42, -8)
    ..cubicTo(42, -32, 14, -38, 0, -20)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Paint()
      ..color = DdSticker.ink
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..save()
      ..scale(size.width / _viewSize)
      ..drawCircle(_shadowCenter, _radius, Paint()..color = DdSticker.ink)
      ..drawCircle(_center, _radius, Paint()..color = DdSticker.pink)
      ..drawCircle(_center, _radius, outline..strokeWidth = _circleOutline)
      ..translate(_beatOrigin.dx, _beatOrigin.dy)
      ..scale(heartScale.value)
      ..translate(_heartCenter.dx - _beatOrigin.dx, _heartCenter.dy - _beatOrigin.dy)
      ..scale(_heartScale)
      ..drawPath(_heart, Paint()..color = DdSticker.yellow)
      ..drawPath(_heart, outline..strokeWidth = _heartOutline)
      ..restore();
  }

  @override
  bool shouldRepaint(_BadgePainter oldDelegate) => oldDelegate.heartScale != heartScale;
}
