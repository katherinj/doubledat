import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../l10n/app_localizations.dart';

/// Pass (60 pt, white with a blue ring) and heart (76 pt, in my duo's color) under the Discover card
/// (DD-UXD-001 section 9, Action button). Disabled while a decision is being sent.
class DiscoverActions extends StatelessWidget {
  const DiscoverActions({
    super.key,
    required this.heartColor,
    required this.onPass,
    required this.onLike,
    required this.busy,
  });

  final Color heartColor;
  final VoidCallback onPass;
  final VoidCallback onLike;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _RoundButton(
          size: DdSize.actionButton,
          color: DdColors.surface,
          border: DdColors.blue,
          icon: Icons.close_rounded,
          label: l10n.discoverPass,
          onPressed: busy ? null : onPass,
        ),
        const SizedBox(width: DdSpace.s8 - DdSpace.s1),
        _RoundButton(
          size: DdSize.heartButton,
          color: heartColor,
          icon: Icons.favorite_rounded,
          label: l10n.discoverLike,
          onPressed: busy ? null : onLike,
          raised: true,
        ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.size,
    required this.color,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.border,
    this.raised = false,
  });

  final double size;
  final Color color;
  final Color? border;
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool raised;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: Material(
          color: color,
          shape: CircleBorder(side: border == null ? BorderSide.none : BorderSide(color: border!, width: 2)),
          elevation: raised ? 4 : 0,
          shadowColor: DdColors.ink.withValues(alpha: 0.3),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: SizedBox.square(
              dimension: size,
              child: Icon(icon, size: size * 0.4, color: onPressed == null ? DdColors.inkMuted : DdColors.ink),
            ),
          ),
        ),
      ),
    );
  }
}
