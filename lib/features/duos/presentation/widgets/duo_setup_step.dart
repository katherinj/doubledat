import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../core/widgets/dd_primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/duo.dart';
import 'avatar_pair.dart';
import 'color_swatches.dart';

/// D03 second step: the friend has joined; name the duo, pick its color, see a preview.
class DuoSetupStep extends StatefulWidget {
  const DuoSetupStep({
    super.key,
    required this.joinedDuo,
    required this.myName,
    required this.unavailableColors,
    required this.busy,
    required this.onCreate,
  });

  final MyDuo joinedDuo;
  final String myName;
  final Set<String> unavailableColors;
  final bool busy;
  final void Function({required String name, required String color}) onCreate;

  @override
  State<DuoSetupStep> createState() => _DuoSetupStepState();
}

class _DuoSetupStepState extends State<DuoSetupStep> {
  final _name = TextEditingController();
  String? _color;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final partner = widget.joinedDuo.partner;
    final partnerName = partner?.firstName ?? l10n.duosYourFriend;
    final color = _color;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FriendRow(name: partnerName, pronouns: partner?.pronouns ?? const []),
        const SizedBox(height: DdSpace.s6),
        Text(l10n.makeDuoNameLabel, style: DdText.label),
        const SizedBox(height: DdSpace.s2),
        TextField(
          controller: _name,
          maxLength: 40,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(hintText: l10n.makeDuoNameHint, counterText: ''),
        ),
        const SizedBox(height: DdSpace.s5),
        Text(l10n.makeDuoColorLabel, style: DdText.label),
        const SizedBox(height: DdSpace.s1),
        Text(l10n.makeDuoColorHelp, style: DdText.caption),
        const SizedBox(height: DdSpace.s3),
        ColorSwatches(
          selected: color,
          unavailable: widget.unavailableColors,
          onSelected: (key) => setState(() => _color = key),
        ),
        const SizedBox(height: DdSpace.s5),
        _Preview(
          myName: widget.myName,
          partnerName: partnerName,
          duoName: _name.text.trim(),
          color: color == null ? DdAppColors.white : DdAppColors.byKey(color),
        ),
        const SizedBox(height: DdSpace.s6),
        DdPrimaryButton(
          label: color == null ? l10n.makeDuoPickColor : l10n.makeDuoCreate(DdAppColors.byKey(color).name),
          loading: widget.busy,
          onPressed: color == null ? null : () => widget.onCreate(name: _name.text, color: color),
        ),
      ],
    );
  }
}

class _FriendRow extends StatelessWidget {
  const _FriendRow({required this.name, required this.pronouns});

  final String name;
  final List<String> pronouns;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(DdSpace.s4),
        decoration: BoxDecoration(
          color: DdColors.surface,
          borderRadius: BorderRadius.circular(DdRadius.md),
          boxShadow: DdElevation.small,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: name,
                  style: DdText.title,
                  children: [
                    if (pronouns.isNotEmpty) TextSpan(text: ' · ${pronouns.join(', ')}', style: DdText.caption),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: DdSpace.s3, vertical: DdSpace.s1),
              decoration: BoxDecoration(
                color: DdColors.success.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(DdRadius.pill),
              ),
              child: Text(l10n.makeDuoFriendJoined, style: DdText.caption.copyWith(color: DdColors.success)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.myName, required this.partnerName, required this.duoName, required this.color});

  final String myName;
  final String partnerName;
  final String duoName;
  final DdAppColor color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pair = l10n.duosPairName(partnerName);
    return Container(
      padding: const EdgeInsets.all(DdSpace.s5),
      decoration: BoxDecoration(
        color: color.color,
        borderRadius: BorderRadius.circular(DdRadius.lg),
        border: Border.all(color: DdColors.border, width: 2),
      ),
      child: Row(
        children: [
          AvatarPair(first: initialOf(myName), second: initialOf(partnerName)),
          const SizedBox(width: DdSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pair, style: DdText.title),
                Text(
                  l10n.makeDuoPreview(duoName.isEmpty ? pair : duoName),
                  style: DdText.caption.copyWith(color: DdColors.ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
