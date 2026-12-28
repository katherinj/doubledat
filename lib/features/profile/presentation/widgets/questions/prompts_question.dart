import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/dd_spacing.dart';
import '../../../../../core/theme/dd_sticker.dart';
import '../../../../../core/widgets/sticker/dd_sticker_button.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../domain/profile.dart';
import '../../../domain/profile_answers.dart';
import '../../profile_labels.dart';
import '../prompt_sheet.dart';

/// Up to three answered prompts, and a button to pick another.
class PromptsQuestion extends StatelessWidget {
  const PromptsQuestion({super.key, required this.answers, required this.update});

  final ProfileAnswers answers;
  final UpdateAnswers update;

  Future<void> _add(BuildContext context) async {
    final taken = [for (final p in answers.prompts) p.prompt];
    final key = await pickPrompt(context, [
      for (final key in promptKeys)
        if (!taken.contains(key)) key,
    ]);
    if (key == null || !context.mounted) return;
    final answer = await writePromptAnswer(context, prompt: key);
    if (answer == null || answer.isEmpty) return;
    update(
      (a) => a.copyWith(
        prompts: [
          ...a.prompts,
          PromptAnswer(prompt: key, answer: answer),
        ],
      ),
    );
  }

  Future<void> _edit(BuildContext context, PromptAnswer current) async {
    final answer = await writePromptAnswer(context, prompt: current.prompt, current: current.answer);
    if (answer == null) return;
    update(
      (a) => a.copyWith(
        prompts: [
          for (final p in a.prompts)
            if (p.prompt != current.prompt) p else if (answer.isNotEmpty) p.copyWith(answer: answer),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final prompt in answers.prompts) ...[
          _AnswerCard(prompt: prompt, onTap: () => _edit(context, prompt)),
          const SizedBox(height: DdSpace.s4),
        ],
        if (answers.prompts.length < maxPrompts)
          DdStickerButton.secondary(label: l10n.promptPick, icon: Icons.add, onPressed: () => _add(context)),
      ],
    );
  }
}

class _AnswerCard extends StatelessWidget {
  const _AnswerCard({required this.prompt, required this.onTap});

  final PromptAnswer prompt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(DdSpace.s4),
          decoration: DdSticker.box(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.prompt(prompt.prompt), style: DdSticker.small.copyWith(color: DdSticker.pinkText)),
              const SizedBox(height: DdSpace.s1),
              Text(prompt.answer, style: DdSticker.choice),
              const SizedBox(height: DdSpace.s2),
              Text(l10n.promptEdit, style: DdSticker.small.copyWith(decoration: TextDecoration.underline)),
            ],
          ),
        ),
      ),
    );
  }
}
