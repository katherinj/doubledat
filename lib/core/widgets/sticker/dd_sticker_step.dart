import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/dd_spacing.dart';
import '../../theme/dd_sticker.dart';
import 'dd_sticker_button.dart';
import 'dd_sticker_heading.dart';
import 'dd_sticker_sparkle.dart';

/// How far along a set of steps is. [label] is read out, like "Profile step 2 of 8".
typedef StepProgress = ({int number, int total, String label});

/// One sign-up screen: back button, progress, tilted heading and a line under it, the questions, and the button at
/// the bottom. Everything scrolls together, so large text and the keyboard never cover anything.
class DdStickerStep extends StatelessWidget {
  const DdStickerStep({
    super.key,
    required this.heading,
    required this.subtitle,
    required this.backLabel,
    required this.onBack,
    required this.children,
    required this.actionLabel,
    required this.onAction,
    this.loading = false,
    this.progress,
    this.tag,
    this.note,
    this.error,
    this.footer,
  });

  final String heading;
  final String subtitle;
  final String backLabel;

  /// Null while something is being saved.
  final VoidCallback? onBack;
  final List<Widget> children;
  final String actionLabel;
  final VoidCallback onAction;
  final bool loading;
  final StepProgress? progress;

  /// A short line under the progress naming this part of sign-up.
  final String? tag;

  /// Reassurance above the button, with a lock.
  final String? note;

  /// What to fix, right above the button. Read out when it appears.
  final String? error;

  /// Under the button.
  final Widget? footer;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Scaffold(
      backgroundColor: DdSticker.blue,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) => SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              // At least the whole screen, so the button sits at the bottom when the questions are short.
              constraints: BoxConstraints(minHeight: viewport.maxHeight),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(DdSpace.s6, DdSpace.s4, DdSpace.s6, DdSpace.s6),
                child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [_top(), _bottom()]),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _top() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _TopBar(backLabel: backLabel, onBack: onBack, progress: progress),
      if (tag case final tag?)
        Padding(
          padding: const EdgeInsets.only(left: DdSize.minTouch + DdSpace.s2),
          child: Text(tag.toUpperCase(), style: DdSticker.tag),
        ),
      const SizedBox(height: DdSpace.s4),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: DdStickerHeading(heading)),
          const DdStickerSparkle(size: 26, color: DdSticker.yellow, degrees: 10),
        ],
      ),
      const SizedBox(height: DdSpace.s2),
      Text(subtitle, style: DdSticker.subtitle),
      const SizedBox(height: DdSpace.s6),
      ...children,
      const SizedBox(height: DdSpace.s4),
    ],
  );

  Widget _bottom() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (error case final error?) DdStickerError(error),
      if (note case final note?) _Note(note),
      const SizedBox(height: DdSpace.s4),
      DdStickerButton.primary(label: actionLabel, loading: loading, onPressed: onAction),
      if (footer case final footer?) ...[const SizedBox(height: DdSpace.s3), footer],
    ],
  );
}

/// What went wrong, in a cream card so it stands out on the blue.
class DdStickerError extends StatelessWidget {
  const DdStickerError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      margin: const EdgeInsets.only(bottom: DdSpace.s3),
      padding: const EdgeInsets.all(DdSpace.s3),
      decoration: DdSticker.box(radius: DdSticker.fieldRadius, shadow: DdSticker.smallShadowOffset),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: DdSticker.pinkText),
          const SizedBox(width: DdSpace.s2),
          Expanded(child: Text(message, style: DdSticker.small)),
        ],
      ),
    ),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Icon(Icons.lock_outline, color: DdSticker.onBlue, size: DdSize.iconSmall),
      const SizedBox(width: DdSpace.s2),
      Expanded(child: Text(text, style: DdSticker.note)),
    ],
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.backLabel, required this.onBack, required this.progress});

  final String backLabel;
  final VoidCallback? onBack;
  final StepProgress? progress;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        tooltip: backLabel,
        onPressed: onBack,
        padding: EdgeInsets.zero,
        icon: Container(
          width: DdSticker.backButton,
          height: DdSticker.backButton,
          decoration: DdSticker.box(radius: DdSticker.backButton, shadow: const Offset(2, 2)),
          child: const Icon(Icons.chevron_left, color: DdSticker.ink),
        ),
      ),
      const SizedBox(width: DdSpace.s2),
      if (progress case final progress?)
        Expanded(
          child: Semantics(
            label: progress.label,
            child: Row(
              children: [
                for (var i = 1; i <= progress.total; i++) ...[
                  if (i > 1) const SizedBox(width: DdSpace.s1 + 2),
                  Expanded(
                    child: Container(
                      height: DdSticker.progressHeight,
                      decoration: BoxDecoration(
                        color: i <= progress.number ? DdSticker.selected : DdSticker.cream,
                        border: Border.all(color: DdSticker.ink, width: DdSticker.thinBorder),
                        borderRadius: BorderRadius.circular(DdRadius.pill),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
    ],
  );
}
