import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/dd_spacing.dart';
import '../../../../../core/theme/dd_sticker.dart';
import '../../../../../core/widgets/sticker/dd_sticker_choice.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../domain/profile.dart';
import '../../../domain/profile_answers.dart';
import '../../profile_labels.dart';
import '../label_dialog.dart';

/// Five optional topics, one answer each. Tapping the picked answer again clears it.
class LifestyleQuestion extends StatelessWidget {
  const LifestyleQuestion({super.key, required this.answers, required this.update});

  final ProfileAnswers answers;
  final UpdateAnswers update;

  void _pick(LifestyleTopic topic, String choice) => update((a) {
    final lifestyle = {...a.lifestyle};
    if (lifestyle.remove(topic) != choice) lifestyle[topic] = choice;
    return a.copyWith(lifestyle: lifestyle);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, topic) in LifestyleTopic.values.indexed) ...[
          if (i > 0) const SizedBox(height: DdSpace.s3),
          Semantics(header: true, child: Text(l10n.topic(topic), style: DdSticker.label)),
          Wrap(
            spacing: DdSpace.s2,
            children: [
              for (final choice in topic.choices)
                DdStickerChip(
                  key: ValueKey((topic, choice)),
                  label: l10n.lifestyle(choice),
                  selected: answers.lifestyle[topic] == choice,
                  onTap: () => _pick(topic, choice),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Up to five interests. Once five are picked the rest are dimmed.
class InterestsQuestion extends StatelessWidget {
  const InterestsQuestion({super.key, required this.answers, required this.update});

  final ProfileAnswers answers;
  final UpdateAnswers update;

  void _toggle(String key) => update((a) {
    final picked = [...a.interests];
    if (!picked.remove(key) && picked.length < maxInterests) picked.add(key);
    return a.copyWith(interests: picked);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final picked = answers.interests;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.interestsPicked(picked.length, maxInterests),
            style: DdSticker.label.copyWith(color: DdSticker.highlight),
          ),
        ),
        const SizedBox(height: DdSpace.s2),
        Wrap(
          spacing: DdSpace.s2,
          runSpacing: DdSpace.s1,
          children: [
            for (final key in interestKeys)
              DdStickerChip(
                label: l10n.interest(key),
                selected: picked.contains(key),
                onTap: picked.contains(key) || picked.length < maxInterests ? () => _toggle(key) : null,
              ),
          ],
        ),
      ],
    );
  }
}

/// Pronouns, on Edit profile: three common sets and anything else.
class PronounsQuestion extends StatelessWidget {
  const PronounsQuestion({super.key, required this.answers, required this.update});

  final ProfileAnswers answers;
  final UpdateAnswers update;

  static const _common = ['she/her', 'he/him', 'they/them'];

  Future<void> _add(BuildContext context) async {
    final label = await showLabelDialog(context, title: AppLocalizations.of(context).profileAddPronounsTitle);
    if (label == null) return;
    update((a) => a.pronouns.contains(label) ? a : a.copyWith(pronouns: [...a.pronouns, label]));
  }

  void _toggle(String pronouns) => update(
    (a) => a.copyWith(
      pronouns: a.pronouns.contains(pronouns) ? ([...a.pronouns]..remove(pronouns)) : [...a.pronouns, pronouns],
    ),
  );

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: DdSpace.s2,
    children: [
      for (final pronouns in {..._common, ...answers.pronouns})
        DdStickerChip(label: pronouns, selected: answers.pronouns.contains(pronouns), onTap: () => _toggle(pronouns)),
      DdStickerChip(label: AppLocalizations.of(context).profileAdd, selected: false, onTap: () => _add(context)),
    ],
  );
}
