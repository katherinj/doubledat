import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../l10n/app_localizations.dart';

/// D08's color card: my duo color + their duo color = the mix and its name (DD-UXD-001 6.3, 6.4).
/// "New color unlocked" shows only when this match unlocked the mix for me. If both duos chose the same
/// color, there is no mix: the card shows that one color and nothing new.
class MixCard extends StatelessWidget {
  const MixCard({super.key, required this.mine, required this.theirs, required this.mix, required this.isNewForMe});

  final DdAppColor mine;
  final DdAppColor theirs;
  final DdAppColor mix;
  final bool isNewForMe;

  static const _swatch = 34.0;
  static const _mixSwatch = 44.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sameColor = mine.key == theirs.key;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: DdSpace.s4 + 2, vertical: DdSpace.s4),
      decoration: BoxDecoration(color: DdColors.surface, borderRadius: BorderRadius.circular(DdRadius.lg)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            sameColor ? l10n.matchSameColor : l10n.matchColorsMixed,
            style: DdText.caption.copyWith(color: DdColors.inkMuted, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: DdSpace.s3 - 2),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: DdSpace.s3 - 2,
            runSpacing: DdSpace.s2,
            children: [
              if (!sameColor) ...[
                ExcludeSemantics(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _Dot(color: mine.color, size: _swatch),
                      const SizedBox(width: DdSpace.s3 - 2),
                      const Text('+', style: DdText.title),
                      const SizedBox(width: DdSpace.s3 - 2),
                      _Dot(color: theirs.color, size: _swatch),
                      const SizedBox(width: DdSpace.s3 - 2),
                      const Text('=', style: DdText.title),
                    ],
                  ),
                ),
              ],
              _Dot(color: mix.color, size: _mixSwatch, ringed: true),
              Text(mix.name, style: DdText.title),
            ],
          ),
          if (isNewForMe && !sameColor) ...[
            const SizedBox(height: DdSpace.s3),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: DdSpace.s3, vertical: DdSpace.s1 + 2),
              decoration: BoxDecoration(color: mix.tint, borderRadius: BorderRadius.circular(DdRadius.pill)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_open_rounded, size: DdSize.iconSmall, color: DdColors.ink),
                  const SizedBox(width: DdSpace.s1 + 2),
                  Flexible(child: Text(l10n.matchNewColor, style: DdText.label)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.size, this.ringed = false});

  final Color color;
  final double size;
  final bool ringed;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: ringed ? Border.all(color: DdColors.surface, width: 3) : null,
        boxShadow: ringed ? DdElevation.small : null,
      ),
    ),
  );
}
