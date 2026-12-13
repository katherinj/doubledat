import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../duos/domain/duo.dart';
import '../../../duos/presentation/widgets/avatar_pair.dart';
import '../duo_names.dart';

/// "SWIPING AS" pills, one per active duo (DD-UXD-001 section 9, Duo switcher pill).
/// Selected = duo color fill with an ink border; unselected = white.
class DuoSwitcher extends StatelessWidget {
  const DuoSwitcher({super.key, required this.duos, required this.selectedId, required this.onSelect});

  final List<MyDuo> duos;
  final String selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.discoverSwipingAs, style: DdText.overline.copyWith(color: DdColors.inkMuted)),
        const SizedBox(height: DdSpace.s2),
        Wrap(
          spacing: DdSpace.s2,
          runSpacing: DdSpace.s2,
          children: [
            for (final d in duos)
              _Pill(myDuo: d, selected: d.duo.id == selectedId, onTap: () => onSelect(d.duo.id), l10n: l10n),
          ],
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.myDuo, required this.selected, required this.onTap, required this.l10n});

  final MyDuo myDuo;
  final bool selected;
  final VoidCallback onTap;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final name = partnerName(l10n, myDuo);
    final color = DdAppColors.byKey(myDuo.duo.color ?? DdAppColors.white.key).color;
    return Semantics(
      button: true,
      selected: selected,
      label: l10n.discoverSwipingAsLabel(name),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DdRadius.pill),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: DdSize.minTouch),
          child: Container(
            padding: const EdgeInsets.fromLTRB(DdSpace.s1 + 2, DdSpace.s1, DdSpace.s4, DdSpace.s1),
            decoration: BoxDecoration(
              color: selected ? color : DdColors.surface,
              borderRadius: BorderRadius.circular(DdRadius.pill),
              border: Border.all(color: selected ? DdColors.ink : DdColors.border, width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: DdSize.switcherAvatar,
                  height: DdSize.switcherAvatar,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: DdColors.surface, shape: BoxShape.circle),
                  child: Text(initialOf(name), style: DdText.overline),
                ),
                const SizedBox(width: DdSpace.s2),
                Flexible(child: Text(l10n.discoverWithFriend(name), style: DdText.label)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
