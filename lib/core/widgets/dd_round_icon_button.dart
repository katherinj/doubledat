import 'package:material_ui/material_ui.dart';

import '../theme/dd_colors.dart';
import '../theme/dd_spacing.dart';

/// A 44 pt round icon button on 70% white, for back and ⋯ over colored headers and photos.
class DdRoundIconButton extends StatelessWidget {
  const DdRoundIconButton({super.key, required this.label, required this.icon, required this.onTap});

  /// What a screen reader says; the icon itself is decorative.
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    // Its own node, so a parent that gathers its children's semantics (like the swipeable Discover card)
    // can't fold it into the parent's label and tap action.
    container: true,
    button: true,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: Material(
      color: DdColors.surface.withValues(alpha: 0.7),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox.square(
          dimension: DdSize.minTouch,
          child: Icon(icon, color: DdColors.ink, size: DdSize.iconMedium),
        ),
      ),
    ),
  );
}
