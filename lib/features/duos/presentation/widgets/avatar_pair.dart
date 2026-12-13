import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_typography.dart';

/// Two overlapping initials avatars. Decorative: the card around it carries the names.
/// White by default (on a colored card); on a white card pass the [duo] color: the first avatar
/// takes the color and the second its tint (DD-UXD-001 section 9, Avatar). Photos replace the
/// initials once photo upload exists.
class AvatarPair extends StatelessWidget {
  const AvatarPair({super.key, required this.first, required this.second, this.size = 44, this.duo});

  final String first;
  final String second;
  final double size;
  final DdAppColor? duo;

  @override
  Widget build(BuildContext context) {
    final overlap = size * 0.3;
    return ExcludeSemantics(
      child: SizedBox(
        width: size * 2 - overlap,
        height: size,
        child: Stack(
          children: [
            _Avatar(initial: first, size: size, fill: duo?.color, textColor: DdColors.pinkText),
            Positioned(
              left: size - overlap,
              child: _Avatar(initial: second, size: size, fill: duo?.tint, textColor: DdColors.blueText),
            ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initial, required this.size, required this.fill, required this.textColor});

  final String initial;
  final double size;
  final Color? fill;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill ?? DdColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: DdColors.surface, width: 2),
        ),
        child: Center(
          child: MediaQuery.withNoTextScaling(
            child: Text(
              initial,
              style: DdText.title.copyWith(color: textColor, fontSize: size * 0.42),
            ),
          ),
        ),
      ),
    );
  }
}

/// First letter of a name, for avatars.
String initialOf(String? name) => (name == null || name.trim().isEmpty) ? '?' : name.trim()[0].toUpperCase();
