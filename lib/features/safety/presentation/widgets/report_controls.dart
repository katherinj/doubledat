import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../l10n/app_localizations.dart';

/// One reason in the D12 list: a 52 pt row with a 22 pt radio circle; selected is an ink ring around a pink dot.
class ReasonRow extends StatelessWidget {
  const ReasonRow({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    inMutuallyExclusiveGroup: true,
    checked: selected,
    button: true,
    excludeSemantics: true,
    label: label,
    onTap: onTap,
    child: InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: DdSize.radioRow),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: DdColors.border)),
        ),
        padding: const EdgeInsets.symmetric(vertical: DdSpace.s2),
        child: Row(
          children: [
            Container(
              width: DdSize.radio,
              height: DdSize.radio,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: selected ? DdColors.ink : DdColors.borderDashed, width: 2),
              ),
              alignment: Alignment.center,
              child: selected
                  ? const DecoratedBox(
                      decoration: BoxDecoration(shape: BoxShape.circle, color: DdColors.pinkStrong),
                      child: SizedBox.square(dimension: DdSize.radioDot),
                    )
                  : null,
            ),
            const SizedBox(width: DdSpace.s3),
            Expanded(child: Text(label, style: DdText.bodyText)),
          ],
        ),
      ),
    ),
  );
}

/// "Also block …" with its one-line explanation and a switch, on the soft pink panel from S13.
class BlockToggle extends StatelessWidget {
  const BlockToggle({super.key, required this.label, required this.hint, required this.value, required this.onChanged});

  final String label;
  final String hint;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Material(
      color: DdColors.bg,
      borderRadius: BorderRadius.circular(DdRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(DdRadius.md),
        onTap: onChanged == null ? null : () => onChanged?.call(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: DdSpace.s3 + 2, vertical: DdSpace.s3),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: DdText.label),
                    Text(hint, style: DdText.caption.copyWith(color: DdColors.inkMuted)),
                  ],
                ),
              ),
              const SizedBox(width: DdSpace.s3),
              Switch(
                value: value,
                onChanged: onChanged,
                activeTrackColor: DdColors.pinkStrong,
                activeThumbColor: DdColors.surface,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Full-width destructive button: white with a 2 pt danger outline and danger text (DD-UXD-001 section 9).
class DangerButton extends StatelessWidget {
  const DangerButton({super.key, required this.label, required this.onPressed, this.loading = false});

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final color = enabled ? DdColors.danger : DdColors.danger.withValues(alpha: 0.4);
    return OutlinedButton(
      onPressed: loading ? null : onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(DdSize.buttonHeight),
        shape: const StadiumBorder(),
        side: BorderSide(color: color, width: 2),
        foregroundColor: DdColors.danger,
        overlayColor: DdColors.danger,
        textStyle: DdText.button,
      ),
      child: loading
          ? SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: DdColors.danger,
                semanticsLabel: AppLocalizations.of(context).loading,
              ),
            )
          : Text(label, style: DdText.button.copyWith(color: color)),
    );
  }
}
