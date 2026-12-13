import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../duos/presentation/widgets/avatar_pair.dart';

/// One side of the match: a duo's name, initials and color.
typedef MatchSide = ({String name, (String, String) initials, Color color});

/// D08's two tilted duo cards with the heart badge between them. They slide in from opposite sides and
/// the heart pops (DD-UXD-001 section 10, Match); with Reduce Motion they appear in place.
/// Fixed geometry from the D08 canvas (a 300×200 box), scaled down on narrow screens.
class MatchCards extends StatefulWidget {
  const MatchCards({
    super.key,
    required this.mine,
    required this.theirs,
    required this.heartColor,
    required this.label,
  });

  final MatchSide mine;
  final MatchSide theirs;

  /// The match's mixed color (DD-UXD-001 6.3).
  final Color heartColor;

  /// Screen-reader summary, e.g. "Kat & Maya matched with Jess & Priya".
  final String label;

  @override
  State<MatchCards> createState() => _MatchCardsState();
}

class _MatchCardsState extends State<MatchCards> with SingleTickerProviderStateMixin {
  static const _width = 300.0;
  static const _height = 200.0;
  static const _tilt = 7 * math.pi / 180;

  late final _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  late final _slide = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.7, curve: Curves.easeOutBack),
  );
  late final _pop = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.6, 1, curve: Curves.elasticOut),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (!_controller.isAnimating && _controller.value == 0) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.label,
      container: true,
      excludeSemantics: true,
      child: MediaQuery.withNoTextScaling(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: _width,
            height: _height,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final shift = (1 - _slide.value) * _width / 2;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 8 - shift,
                      top: 10,
                      child: Transform.rotate(
                        angle: -_tilt,
                        child: _Card(side: widget.mine),
                      ),
                    ),
                    Positioned(
                      right: 8 - shift,
                      top: 10,
                      child: Transform.rotate(
                        angle: _tilt,
                        child: _Card(side: widget.theirs),
                      ),
                    ),
                    Positioned(
                      left: (_width - DdSize.actionButton) / 2,
                      top: 66,
                      child: Transform.scale(
                        scale: _pop.value.clamp(0, 1.2),
                        child: _Heart(color: widget.heartColor),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.side});

  final MatchSide side;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      height: 170,
      padding: const EdgeInsets.fromLTRB(DdSpace.s3, DdSpace.s5, DdSpace.s3, DdSpace.s4 - 2),
      decoration: BoxDecoration(
        color: side.color,
        borderRadius: BorderRadius.circular(DdRadius.lg),
        boxShadow: DdElevation.card,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AvatarPair(first: side.initials.$1, second: side.initials.$2, size: 50),
          Text(
            side.name,
            style: DdText.title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _Heart extends StatelessWidget {
  const _Heart({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: DdSize.actionButton,
      height: DdSize.actionButton,
      decoration: const BoxDecoration(color: DdColors.surface, shape: BoxShape.circle, boxShadow: DdElevation.card),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.favorite_rounded, color: color, size: 30),
          const Icon(Icons.favorite_border_rounded, color: DdColors.ink, size: 30),
        ],
      ),
    );
  }
}
