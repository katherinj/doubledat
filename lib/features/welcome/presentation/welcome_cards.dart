import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/dd_colors.dart';
import '../../../core/theme/dd_motion.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/theme/dd_typography.dart';
import '../../../l10n/app_localizations.dart';

/// The D01 hero: tilted "You two / Them two" cards, a heart badge in the gap between them,
/// a date ticket and sparkles. Decorative, so it is hidden from screen readers and drawn at a
/// fixed size (scaled down on narrow screens); the real copy below it scales with text size.
///
/// The sparkles twinkle with a small glint and the small hearts beat softly, each on its own offset loop
/// (DD-UXD-001 section 11); with Reduce Motion on they hold still.
///
/// Positions and sizes are the illustration's own geometry from the D01 canvas (a 300×300 box).
class WelcomeCards extends StatelessWidget {
  const WelcomeCards({super.key});

  static const _size = 300.0;
  static const _cardWidth = 132.0;
  static const _cardHeight = 176.0;
  static const _cardInset = 4.0;
  static const _cardTop = 24.0;
  static const _cardTilt = 7 * math.pi / 180;
  static const _badge = 60.0;
  static const _badgeTop = 84.0;
  static const _ticketTop = 232.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ExcludeSemantics(
      child: MediaQuery.withNoTextScaling(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox.square(
            dimension: _size,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: _cardInset,
                  top: _cardTop,
                  child: Transform.rotate(
                    angle: -_cardTilt,
                    child: _DuoCard(color: DdColors.pink, label: l10n.welcomeYouTwo),
                  ),
                ),
                Positioned(
                  right: _cardInset,
                  top: _cardTop,
                  child: Transform.rotate(
                    angle: _cardTilt,
                    child: _DuoCard(color: DdColors.blue, label: l10n.welcomeThemTwo),
                  ),
                ),
                const Positioned(left: (_size - _badge) / 2, top: _badgeTop, child: _HeartBadge()),
                Positioned(
                  left: 0,
                  right: 0,
                  top: _ticketTop,
                  child: Center(child: _DateTicket(label: l10n.welcomeTicket)),
                ),
                const Positioned(left: 140, top: 22, child: _Heart(size: 20, color: DdColors.pinkStrong, phase: 0)),
                const Positioned(left: 144, top: 160, child: _Heart(size: 14, color: DdColors.blueStrong, phase: 0.5)),
                const Positioned(right: -8, top: 0, child: _Sparkle(size: 22, color: DdColors.pinkStrong, phase: 0)),
                const Positioned(
                  left: -8,
                  top: 214,
                  child: _Sparkle(size: 18, color: DdColors.blueStrong, phase: 0.35),
                ),
                const Positioned(
                  right: 18,
                  top: 222,
                  child: _Sparkle(size: 12, color: DdColors.pinkStrong, phase: 0.68),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A duo card: the XO pair at the top, the label at the bottom, so the middle stays clear for
/// the heart badge that overlaps the cards' inner edges.
class _DuoCard extends StatelessWidget {
  const _DuoCard({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: WelcomeCards._cardWidth,
      height: WelcomeCards._cardHeight,
      padding: const EdgeInsets.fromLTRB(DdSpace.s3, DdSpace.s5, DdSpace.s3, DdSpace.s4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(DdRadius.lg),
        boxShadow: DdElevation.card,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const _XoPair(),
          Text(label, style: DdText.title),
        ],
      ),
    );
  }
}

/// Two overlapping letter circles, X in front of O.
class _XoPair extends StatelessWidget {
  const _XoPair();

  static const _circle = 54.0;
  static const _overlap = 10.0;

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: _circle * 2 - _overlap,
      height: _circle,
      child: Stack(
        children: [
          Positioned(
            left: _circle - _overlap,
            child: _Letter(letter: 'O', color: DdColors.blueText),
          ),
          Positioned(
            left: 0,
            child: _Letter(letter: 'X', color: DdColors.pinkText),
          ),
        ],
      ),
    );
  }
}

class _Letter extends StatelessWidget {
  const _Letter({required this.letter, required this.color});

  final String letter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _XoPair._circle,
      height: _XoPair._circle,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: DdColors.surface, shape: BoxShape.circle, boxShadow: DdElevation.small),
      child: Text(letter, style: DdText.logo.copyWith(color: color)),
    );
  }
}

/// White circle with a pink heart outlined in ink.
class _HeartBadge extends StatelessWidget {
  const _HeartBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: WelcomeCards._badge,
      height: WelcomeCards._badge,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: DdColors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: DdColors.border),
        boxShadow: DdElevation.card,
      ),
      child: const Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.favorite, color: DdColors.pink, size: 30),
          Icon(Icons.favorite_border, color: DdColors.ink, size: 30),
        ],
      ),
    );
  }
}

class _DateTicket extends StatelessWidget {
  const _DateTicket({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: DdSpace.s4, vertical: DdSpace.s2 + 2),
      decoration: BoxDecoration(
        color: DdColors.surface,
        borderRadius: BorderRadius.circular(DdRadius.md),
        border: Border.all(color: DdColors.border),
        boxShadow: DdElevation.small,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.calendar_today_outlined, size: DdSize.iconSmall, color: DdColors.ink),
          const SizedBox(width: DdSpace.s2 + 2),
          Flexible(
            child: Text(label, style: DdText.label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

/// Runs [builder] on a repeating 0–1 clock of length [period], starting [phase] of the way in, so
/// neighbours never move together. With Reduce Motion on, [builder] gets null: draw the resting state.
class _Looping extends StatefulWidget {
  const _Looping({required this.period, required this.phase, required this.builder});

  final Duration period;
  final double phase;
  final Widget Function(double? t) builder;

  @override
  State<_Looping> createState() => _LoopingState();
}

class _LoopingState extends State<_Looping> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: widget.period);
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller
        ..value = widget.phase
        ..repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_still) return widget.builder(null);
    return AnimatedBuilder(animation: _controller, builder: (_, _) => widget.builder(_controller.value));
  }
}

/// Builds a looping tween from (end of segment, value) stops, starting at [start], eased in and out.
Animatable<double> _keyframes(double start, List<(double, double)> stops) {
  final items = <TweenSequenceItem<double>>[];
  var at = 0.0;
  var from = start;
  for (final (end, to) in stops) {
    items.add(
      TweenSequenceItem(
        tween: Tween(begin: from, end: to).chain(CurveTween(curve: Curves.easeInOut)),
        weight: end - at,
      ),
    );
    at = end;
    from = to;
  }
  return TweenSequence(items);
}

/// Small hearts: rest, then a soft double beat.
final _heartScale = _keyframes(1, [(0.60, 1), (0.66, 1.16), (0.72, 1), (0.78, 1.1), (0.86, 1), (1, 1)]);

/// Sparkles: grow, brighten and turn a little, hold at the peak, then settle.
final _sparkleScale = _keyframes(0.72, [(0.45, 1.1), (0.55, 1.05), (1, 0.72)]);
final _sparkleTurn = _keyframes(0, [(0.45, 18), (0.55, 22), (1, 0)]);
final _sparkleOpacity = _keyframes(0.5, [(0.45, 1), (0.55, 1), (1, 0.5)]);

/// The white glint shows only around the sparkle's peak.
final _glint = _keyframes(0, [(0.38, 0), (0.5, 1), (0.62, 0), (1, 0)]);

class _Heart extends StatelessWidget {
  const _Heart({required this.size, required this.color, required this.phase});

  final double size;
  final Color color;
  final double phase;

  @override
  Widget build(BuildContext context) => _Looping(
    period: DdMotion.heartbeat,
    phase: phase,
    builder: (t) => Transform.scale(
      scale: t == null ? 1 : _heartScale.transform(t),
      child: Icon(Icons.favorite, size: size, color: color),
    ),
  );
}

/// Four-point sparkle that twinkles, with a white glint at its brightest.
class _Sparkle extends StatelessWidget {
  const _Sparkle({required this.size, required this.color, required this.phase});

  final double size;
  final Color color;
  final double phase;

  @override
  Widget build(BuildContext context) => _Looping(
    period: DdMotion.twinkle,
    phase: phase,
    builder: (t) {
      final paint = CustomPaint(
        size: Size.square(size),
        painter: _SparklePainter(color, glint: t == null ? 0 : _glint.transform(t)),
      );
      if (t == null) return paint;
      return Opacity(
        opacity: _sparkleOpacity.transform(t),
        child: Transform.rotate(
          angle: _sparkleTurn.transform(t) * math.pi / 180,
          child: Transform.scale(scale: _sparkleScale.transform(t), child: paint),
        ),
      );
    },
  );
}

class _SparklePainter extends CustomPainter {
  const _SparklePainter(this.color, {required this.glint});

  final Color color;

  /// 0 = no glint; 1 = the glint at full size and brightness.
  final double glint;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final path = Path()
      ..moveTo(12 * s, 2 * s)
      ..lineTo(14.2 * s, 9.8 * s)
      ..lineTo(22 * s, 12 * s)
      ..lineTo(14.2 * s, 14.2 * s)
      ..lineTo(12 * s, 22 * s)
      ..lineTo(9.8 * s, 14.2 * s)
      ..lineTo(2 * s, 12 * s)
      ..lineTo(9.8 * s, 9.8 * s)
      ..close();
    canvas.drawPath(path, Paint()..color = color);

    if (glint <= 0) return;
    final reach = 7 * s * (0.4 + 0.6 * glint);
    final center = Offset(12 * s, 12 * s);
    final stroke = Paint()
      ..color = DdColors.surface.withValues(alpha: glint)
      ..strokeWidth = 1.6 * s
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(center.translate(0, -reach), center.translate(0, reach), stroke)
      ..drawLine(center.translate(-reach, 0), center.translate(reach, 0), stroke);
  }

  @override
  bool shouldRepaint(_SparklePainter oldDelegate) => oldDelegate.color != color || oldDelegate.glint != glint;
}
