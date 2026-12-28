import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_messages.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_sticker.dart';
import '../../../../core/widgets/sticker/dd_sticker_field.dart';
import '../../../../core/widgets/sticker/dd_sticker_step.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/profile_answers.dart';
import '../edit_profile_controller.dart';
import 'questions/about_question.dart';
import 'questions/chip_questions.dart';
import 'questions/choice_questions.dart';
import 'questions/city_question.dart';
import 'questions/height_question.dart';
import 'questions/prompts_question.dart';
import 'questions/range_question.dart';

/// Every question on one page, filled in with [initial].
class EditProfileForm extends ConsumerStatefulWidget {
  const EditProfileForm({super.key, required this.initial, required this.onClose});

  final ProfileAnswers initial;
  final VoidCallback onClose;

  @override
  ConsumerState<EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends ConsumerState<EditProfileForm> {
  late final _savedCity = widget.initial.city;
  late var _answers = widget.initial;
  late final _bio = TextEditingController(text: widget.initial.bio);

  @override
  void dispose() {
    _bio.dispose();
    super.dispose();
  }

  void _update(ProfileAnswers Function(ProfileAnswers answers) change) {
    if (mounted) setState(() => _answers = change(_answers));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final saving = ref.watch(editProfileControllerProvider);
    return DdStickerStep(
      heading: l10n.profileEditTitle,
      subtitle: l10n.profileEditSubtitle,
      backLabel: l10n.back,
      onBack: widget.onClose,
      actionLabel: l10n.profileEditSave,
      loading: saving.isLoading,
      onAction: () =>
          ref.read(editProfileControllerProvider.notifier).save(_answers, savedCity: _savedCity, today: DateTime.now()),
      error: switch (saving) {
        AsyncError(:final Failure error, isLoading: false) => failureMessage(l10n, error),
        _ => null,
      },
      children: [
        NameQuestion(answers: _answers, update: _update),
        _Section(l10n.profilePronouns, PronounsQuestion(answers: _answers, update: _update)),
        _Section(l10n.profileBio, _bioField(l10n)),
        _Section(l10n.setupGenderTitle, GenderQuestion(answers: _answers, update: _update)),
        _Section(l10n.editHeight, HeightQuestion(answers: _answers, update: _update)),
        _Section(l10n.setupLocationTitle, CityQuestion(answers: _answers, update: _update)),
        _Section(l10n.setupLifestyleTitle, LifestyleQuestion(answers: _answers, update: _update)),
        _Section(l10n.setupInterestsTitle, InterestsQuestion(answers: _answers, update: _update)),
        _Section(l10n.editPrompts, PromptsQuestion(answers: _answers, update: _update)),
        _Section(l10n.setupMeetTitle, MeetQuestion(answers: _answers, update: _update)),
        _Section(l10n.setupRangeTitle, RangeQuestion(answers: _answers, update: _update, showDistance: false)),
        _Section(l10n.setupGoalTitle, GoalQuestion(answers: _answers, update: _update)),
      ],
    );
  }

  Widget _bioField(AppLocalizations l10n) => DdStickerField(
    key: const ValueKey('bio'),
    controller: _bio,
    label: l10n.profileBio,
    showLabel: false,
    hint: l10n.profileBioHint,
    maxLines: 5,
    textCapitalization: TextCapitalization.sentences,
    inputFormatters: [LengthLimitingTextInputFormatter(300)],
    onChanged: (bio) => _update((a) => a.copyWith(bio: bio)),
  );
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.question);

  final String title;
  final Widget question;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: DdSpace.s8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: DdSticker.choice.copyWith(color: DdSticker.onBlue)),
        ),
        const SizedBox(height: DdSpace.s3),
        question,
      ],
    ),
  );
}
