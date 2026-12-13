import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../l10n/app_localizations.dart';

/// "(my color) (their color) = your chat color, Cotton candy" at the top of the chat.
class ColorPill extends StatelessWidget {
  const ColorPill({super.key, required this.mine, required this.theirs, required this.mixName});

  final Color mine;
  final Color theirs;
  final String mixName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Semantics(
        container: true,
        label: l10n.chatColorPillLabel(mixName),
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: DdSpace.s3, vertical: DdSpace.s1 + 2),
          decoration: BoxDecoration(color: DdColors.surface, borderRadius: BorderRadius.circular(DdRadius.pill)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Dot(color: mine),
              const SizedBox(width: DdSpace.s1 + 2),
              _Dot(color: theirs),
              const SizedBox(width: DdSpace.s1 + 2),
              Flexible(
                child: Text(l10n.chatColorPill(mixName), style: DdText.caption.copyWith(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: DdSize.chatPillDot,
    child: DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );
}

/// The icebreaker at the start of a chat: white, 18 pt radius, 2 pt dashed border in the mix color
/// (DD-UXD-001 section 9, Icebreaker card).
class IcebreakerCard extends StatelessWidget {
  const IcebreakerCard({super.key, required this.prompt, required this.mix});

  final String prompt;
  final Color mix;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CustomPaint(
      foregroundPainter: _DashedBorder(color: mix, radius: DdRadius.md + 2),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: DdSpace.s4 - 2, vertical: DdSpace.s3),
        decoration: BoxDecoration(color: DdColors.surface, borderRadius: BorderRadius.circular(DdRadius.md + 2)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.chatIcebreaker,
              style: DdText.caption.copyWith(color: DdColors.inkMuted, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: DdSpace.s1),
            Text(prompt, style: DdText.bodyText.copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder({required this.color, required this.radius});

  final Color color;
  final double radius;

  static const _dash = 6.0;
  static const _gap = 4.0;
  static const _width = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _width;
    final rect = Offset.zero & size;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect.deflate(_width / 2), Radius.circular(radius - _width / 2)));
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += _dash + _gap) {
        canvas.drawPath(metric.extractPath(d, d + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color || old.radius != radius;
}

/// One message: the sender's first name above a bubble in their duo's color. My duo's messages sit on the
/// right with the small corner bottom right; the other duo's on the left (DD-UXD-001 D09, S09).
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.name,
    required this.body,
    required this.color,
    required this.mine,
    this.onLongPress,
  });

  final String name;
  final String body;
  final Color color;
  final bool mine;

  /// Reports the message (DD-UXD-001 section 11: long-press a bubble). Null for my duo's own messages.
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const round = Radius.circular(DdRadius.md + 2);
    const tail = Radius.circular(DdRadius.bubbleTail);
    final maxWidth = MediaQuery.sizeOf(context).width * DdSize.bubbleMaxWidthFactor;

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Semantics(
          container: true,
          label: l10n.chatBubbleLabel(name, body),
          excludeSemantics: true,
          onLongPress: onLongPress,
          onLongPressHint: onLongPress == null ? null : l10n.messageReportHint,
          child: GestureDetector(
            onLongPress: onLongPress,
            child: Column(
              crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: DdSpace.s1 + 2),
                  child: Text(
                    name,
                    style: DdText.caption.copyWith(color: DdColors.inkMuted, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: DdSpace.s1),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: DdSpace.s4 - 2, vertical: DdSpace.s2 + 2),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.only(
                      topLeft: round,
                      topRight: round,
                      bottomLeft: mine ? round : tail,
                      bottomRight: mine ? tail : round,
                    ),
                  ),
                  child: Text(body, style: DdText.bodyText),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
