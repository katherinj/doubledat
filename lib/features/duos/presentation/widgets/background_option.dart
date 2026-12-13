import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../l10n/app_localizations.dart';

/// One row on D15 (DD-UXD-001 section 9, Background option row): swatch, name, where it came
/// from, and a radio. Locked rows are faded and can't be picked.
class BackgroundOption extends StatelessWidget {
  const BackgroundOption({
    super.key,
    required this.color,
    required this.source,
    required this.selected,
    this.onTap,
    this.locked = false,
  });

  final DdAppColor color;
  final String source;
  final bool selected;
  final VoidCallback? onTap;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: DdSpace.s3),
      child: Semantics(
        button: !locked,
        inMutuallyExclusiveGroup: !locked,
        checked: locked ? null : selected,
        enabled: !locked,
        child: Opacity(
          opacity: locked ? 0.55 : 1,
          child: Material(
            color: DdColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(DdRadius.md),
              side: BorderSide(color: selected ? DdColors.ink : DdColors.border, width: 2),
            ),
            child: InkWell(
              onTap: locked ? null : onTap,
              borderRadius: BorderRadius.circular(DdRadius.md),
              child: Padding(
                padding: const EdgeInsets.all(DdSpace.s3),
                child: Row(
                  children: [
                    Container(
                      width: DdSize.minTouch,
                      height: DdSize.minTouch,
                      decoration: BoxDecoration(
                        color: color.color,
                        shape: BoxShape.circle,
                        border: Border.all(color: DdColors.border, width: 2),
                      ),
                      child: locked
                          ? const Icon(Icons.lock_outline, size: DdSize.iconSmall, color: DdColors.inkMuted)
                          : null,
                    ),
                    const SizedBox(width: DdSpace.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(color.name, style: DdText.title),
                          if (source.isNotEmpty) Text(source, style: DdText.caption),
                        ],
                      ),
                    ),
                    if (locked)
                      Text(l10n.backgroundLocked, style: DdText.caption)
                    else
                      ExcludeSemantics(
                        child: Icon(
                          selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                          color: selected ? DdColors.ink : DdColors.inkMuted,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
