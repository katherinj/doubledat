import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/theme/dd_sticker.dart';
import '../../../core/widgets/sticker/dd_sticker_choice.dart';
import '../../../core/widgets/sticker/dd_sticker_step.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/profile_answers.dart';
import '../domain/profile_checks.dart';
import 'profile_setup_controller.dart';
import 'widgets/age_dialog.dart';
import 'widgets/questions/about_question.dart';
import 'widgets/questions/chip_questions.dart';
import 'widgets/questions/choice_questions.dart';
import 'widgets/questions/city_question.dart';
import 'widgets/questions/height_question.dart';
import 'widgets/questions/prompts_question.dart';
import 'widgets/questions/range_question.dart';
import 'widgets/setup_photo_slots.dart';

/// D02 Your profile: eight steps about the person, then three about who they want to meet.
class ProfileSetupScreen extends ConsumerWidget {
  const ProfileSetupScreen({super.key, this.clock = DateTime.now});

  /// Injected so tests can fix "today" for the 18+ check.
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(profileSetupControllerProvider);
    final controller = ref.read(profileSetupControllerProvider.notifier);
    final step = state.step;
    final copy = _copy(l10n, step);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (_, _) {
        // The system back gesture goes back a step; it never signs out.
        if (step.index > 0) controller.back();
      },
      child: DdStickerStep(
        // Each step starts scrolled to the top.
        key: ValueKey(step),
        heading: copy.heading,
        subtitle: copy.subtitle,
        note: copy.note,
        tag: step.isLookingFor ? l10n.setupLookingForTag : null,
        progress: (number: step.number, total: step.total, label: l10n.setupProgress(step.number, step.total)),
        backLabel: step.index == 0 ? l10n.setupUseAnotherAccount : l10n.back,
        onBack: state.busy || state.saved ? null : controller.back,
        actionLabel: switch (step) {
          SetupStep.prompts => l10n.setupFinishProfile,
          SetupStep.goal => l10n.setupDone,
          _ => l10n.setupContinue,
        },
        loading: state.busy,
        onAction: () => _next(context, controller),
        error: switch (state.failure) {
          final failure? => failureMessage(l10n, failure),
          null => null,
        },
        footer: switch (step) {
          SetupStep.lifestyle => DdStickerLink(
            label: l10n.setupSkip,
            onPressed: () => controller.skipLifestyle(today: clock()),
          ),
          SetupStep.goal when state.failure is PhotosNotSavedFailure => DdStickerLink(
            label: l10n.profileSkipPhotos,
            onPressed: controller.finish,
          ),
          _ => null,
        },
        children: _questions(l10n, state, controller.update),
      ),
    );
  }

  /// Moves on, after checking that the birthday gives the right age.
  Future<void> _next(BuildContext context, ProfileSetupController controller) async {
    final today = clock();
    if (controller.birthdayToConfirm(today: today) case final birthdate?) {
      final right = await confirmAge(context, age: ageOn(birthdate, today), birthdate: birthdate);
      if (!right || !context.mounted) return;
      controller.confirmBirthday(birthdate);
    }
    await controller.next(today: today);
  }

  List<Widget> _questions(AppLocalizations l10n, ProfileSetupState state, UpdateAnswers update) {
    final answers = state.answers;
    return switch (state.step) {
      SetupStep.about => [
        NameQuestion(answers: answers, update: update),
        const SizedBox(height: DdSpace.s5),
        BirthdayQuestion(answers: answers, update: update),
        const SizedBox(height: DdSpace.s3),
        Text(l10n.setupAboutBirthdayFixed, style: DdSticker.note),
      ],
      SetupStep.gender => [GenderQuestion(answers: answers, update: update)],
      SetupStep.height => [HeightQuestion(answers: answers, update: update)],
      SetupStep.location => [CityQuestion(answers: answers, update: update)],
      SetupStep.photos => [
        const SetupPhotoSlots(),
        const SizedBox(height: DdSpace.s3),
        Text(l10n.setupPhotosTip, style: DdSticker.note),
      ],
      SetupStep.lifestyle => [LifestyleQuestion(answers: answers, update: update)],
      SetupStep.interests => [InterestsQuestion(answers: answers, update: update)],
      SetupStep.prompts => [PromptsQuestion(answers: answers, update: update)],
      SetupStep.meet => [MeetQuestion(answers: answers, update: update)],
      SetupStep.range => [RangeQuestion(answers: answers, update: update)],
      SetupStep.goal => [GoalQuestion(answers: answers, update: update)],
    };
  }

  ({String heading, String subtitle, String? note}) _copy(AppLocalizations l10n, SetupStep step) => switch (step) {
    SetupStep.about => (heading: l10n.setupAboutTitle, subtitle: l10n.setupAboutSubtitle, note: l10n.setupAboutNote),
    SetupStep.gender => (
      heading: l10n.setupGenderTitle,
      subtitle: l10n.setupGenderSubtitle,
      note: l10n.setupChangeLater,
    ),
    SetupStep.height => (
      heading: l10n.setupHeightTitle,
      subtitle: l10n.setupHeightSubtitle,
      note: l10n.setupHeightNote,
    ),
    SetupStep.location => (
      heading: l10n.setupLocationTitle,
      subtitle: l10n.setupLocationSubtitle,
      note: l10n.setupLocationNote,
    ),
    SetupStep.photos => (heading: l10n.setupPhotosTitle, subtitle: l10n.setupPhotosSubtitle, note: null),
    SetupStep.lifestyle => (
      heading: l10n.setupLifestyleTitle,
      subtitle: l10n.setupLifestyleSubtitle,
      note: l10n.setupLifestyleNote,
    ),
    SetupStep.interests => (
      heading: l10n.setupInterestsTitle,
      subtitle: l10n.setupInterestsSubtitle,
      note: l10n.setupChangeLater,
    ),
    SetupStep.prompts => (
      heading: l10n.setupPromptsTitle,
      subtitle: l10n.setupPromptsSubtitle,
      note: l10n.setupPromptsNote,
    ),
    SetupStep.meet => (heading: l10n.setupMeetTitle, subtitle: l10n.setupMeetSubtitle, note: l10n.setupMeetNote),
    SetupStep.range => (heading: l10n.setupRangeTitle, subtitle: l10n.setupRangeSubtitle, note: l10n.setupRangeNote),
    SetupStep.goal => (heading: l10n.setupGoalTitle, subtitle: l10n.setupGoalSubtitle, note: l10n.setupChangeLater),
  };
}
