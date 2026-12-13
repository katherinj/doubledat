import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../errors/failure.dart';
import '../errors/failure_messages.dart';
import '../theme/dd_colors.dart';
import '../theme/dd_spacing.dart';
import '../theme/dd_typography.dart';

/// A white card with a title, body and optional action: empty states and limits.
class DdMessageState extends StatelessWidget {
  const DdMessageState({super.key, required this.title, this.body, this.action});

  final String title;
  final String? body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(DdSpace.s6),
      decoration: BoxDecoration(
        color: DdColors.surface,
        borderRadius: BorderRadius.circular(DdRadius.lg),
        boxShadow: DdElevation.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(title, style: DdText.h3)),
          if (body case final body?) ...[
            const SizedBox(height: DdSpace.s2),
            Text(body, style: DdText.bodyText.copyWith(color: DdColors.inkMuted)),
          ],
          if (action case final action?) ...[const SizedBox(height: DdSpace.s5), action],
        ],
      ),
    );
  }
}

/// A friendly error with a try-again button. Never shows raw error text.
class DdErrorState extends StatelessWidget {
  const DdErrorState({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = switch (error) {
      final Failure failure => failure,
      _ => const UnknownFailure(),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: DdSpace.s6),
        Text(failureMessage(l10n, failure), style: DdText.bodyText, textAlign: TextAlign.center),
        const SizedBox(height: DdSpace.s4),
        OutlinedButton(onPressed: onRetry, child: Text(l10n.tryAgain)),
      ],
    );
  }
}

/// A centered spinner with a screen-reader label.
class DdLoadingState extends StatelessWidget {
  const DdLoadingState({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: DdSpace.s8),
    child: Center(child: CircularProgressIndicator(semanticsLabel: AppLocalizations.of(context).loading)),
  );
}
