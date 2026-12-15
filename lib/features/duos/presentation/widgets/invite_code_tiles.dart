import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../l10n/app_localizations.dart';

/// An invite code as one tile per character, pink and blue in turn, so XO482913 reads as the brand's X and O
/// then the digits (DD-UXD-001 D03). Shrinks to fit narrow screens and large text; read aloud as one code.
class InviteCodeTiles extends StatelessWidget {
  const InviteCodeTiles({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final characters = code.split('');
    return Semantics(
      container: true,
      label: AppLocalizations.of(context).makeDuoCodeSpoken(characters.join(' ')),
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, character) in characters.indexed) ...[
              if (i > 0) const SizedBox(width: DdSpace.s2),
              _Tile(character: character, color: i.isEven ? DdColors.pinkSoft : DdColors.blueSoft),
            ],
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.character, required this.color});

  final String character;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: DdSize.codeTileWidth, minHeight: DdSize.codeTileHeight),
    padding: const EdgeInsets.symmetric(horizontal: DdSpace.s1),
    alignment: Alignment.center,
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(DdRadius.sm)),
    child: Text(character, style: DdText.h2),
  );
}
