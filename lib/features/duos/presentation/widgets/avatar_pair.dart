import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../photos/presentation/widgets/person_photo.dart';

/// Two overlapping initials avatars. Decorative: the card around it carries the names.
/// White by default (on a colored card); on a white card pass the [duo] color: the first avatar
/// takes the color and the second its tint (DD-UXD-001 section 9, Avatar). Given [firstId] and [secondId],
/// each avatar shows that person's main photo when I may see one.
class AvatarPair extends StatelessWidget {
  const AvatarPair({
    super.key,
    required this.first,
    required this.second,
    this.size = 44,
    this.duo,
    this.firstId,
    this.secondId,
  });

  final String first;
  final String second;
  final double size;
  final DdAppColor? duo;
  final String? firstId;
  final String? secondId;

  @override
  Widget build(BuildContext context) {
    final overlap = size * 0.3;
    return ExcludeSemantics(
      child: SizedBox(
        width: size * 2 - overlap,
        height: size,
        child: Stack(
          children: [
            _Avatar(initial: first, userId: firstId, size: size, fill: duo?.color, textColor: DdColors.pinkText),
            Positioned(
              left: size - overlap,
              child: _Avatar(
                initial: second,
                userId: secondId,
                size: size,
                fill: duo?.tint,
                textColor: DdColors.blueText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.initial,
    required this.userId,
    required this.size,
    required this.fill,
    required this.textColor,
  });

  final String initial;
  final String? userId;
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
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: ClipOval(
            child: switch (userId) {
              final id? => PersonPhotoById(userId: id, fallback: initials),
              null => initials,
            },
          ),
        ),
      ),
    );
  }

  Widget get initials => Center(
    child: MediaQuery.withNoTextScaling(
      child: Text(
        initial,
        style: DdText.title.copyWith(color: textColor, fontSize: size * 0.42),
      ),
    ),
  );
}

/// First letter of a name, for avatars.
String initialOf(String? name) => (name == null || name.trim().isEmpty) ? '?' : name.trim()[0].toUpperCase();
