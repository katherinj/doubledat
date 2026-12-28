import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/dd_spacing.dart';
import '../../../../../core/widgets/sticker/dd_sticker_button.dart';
import '../../../../../core/widgets/sticker/dd_sticker_choice.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../domain/profile.dart';
import '../../../domain/profile_answers.dart';
import '../../profile_labels.dart';
import '../label_dialog.dart';

List<String> _toggled(List<String> list, String value) =>
    list.contains(value) ? ([...list]..remove(value)) : [...list, value];

/// How someone identifies: any of the three that matching uses, plus their own words.
class GenderQuestion extends StatelessWidget {
  const GenderQuestion({super.key, required this.answers, required this.update});

  final ProfileAnswers answers;
  final UpdateAnswers update;

  Future<void> _describe(BuildContext context) async {
    final label = await showLabelDialog(context, title: AppLocalizations.of(context).profileSelfDescribeTitle);
    if (label == null) return;
    update((a) => a.genderIdentity.contains(label) ? a : a.copyWith(genderIdentity: [...a.genderIdentity, label]));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final own = answers.genderIdentity.where((g) => !GenderKeys.all.contains(g));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final key in [...GenderKeys.all, ...own]) ...[
          DdStickerChoice(
            label: l10n.gender(key),
            single: false,
            selected: answers.genderIdentity.contains(key),
            onTap: () => update((a) => a.copyWith(genderIdentity: _toggled(a.genderIdentity, key))),
          ),
          const SizedBox(height: DdSpace.s3),
        ],
        DdStickerButton.secondary(label: l10n.genderMore, onPressed: () => _describe(context)),
        const SizedBox(height: DdSpace.s4),
        DdStickerCheckbox(
          label: l10n.genderShow,
          value: answers.showGender,
          onChanged: (show) => update((a) => a.copyWith(showGender: show)),
        ),
      ],
    );
  }
}

/// Who someone wants to meet: any of the three, or everyone.
class MeetQuestion extends StatelessWidget {
  const MeetQuestion({super.key, required this.answers, required this.update});

  final ProfileAnswers answers;
  final UpdateAnswers update;

  static const _order = [GenderKeys.man, GenderKeys.woman, GenderKeys.nonbinary];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final everyone = GenderKeys.all.every(answers.interestedIn.contains);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final key in _order) ...[
          DdStickerChoice(
            label: l10n.meet(key),
            single: false,
            selected: answers.interestedIn.contains(key),
            onTap: () => update((a) => a.copyWith(interestedIn: _toggled(a.interestedIn, key))),
          ),
          const SizedBox(height: DdSpace.s3),
        ],
        DdStickerChoice(
          label: l10n.datingEveryone,
          single: false,
          selected: everyone,
          onTap: () => update((a) => a.copyWith(interestedIn: everyone ? const [] : GenderKeys.all)),
        ),
      ],
    );
  }
}

/// What someone is looking for: one of four.
class GoalQuestion extends StatelessWidget {
  const GoalQuestion({super.key, required this.answers, required this.update});

  final ProfileAnswers answers;
  final UpdateAnswers update;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, key) in lookingForKeys.indexed) ...[
          if (i > 0) const SizedBox(height: DdSpace.s3),
          DdStickerChoice(
            label: l10n.goal(key).title,
            detail: l10n.goal(key).detail,
            selected: answers.lookingFor == key,
            onTap: () => update((a) => a.copyWith(lookingFor: key)),
          ),
        ],
      ],
    );
  }
}
