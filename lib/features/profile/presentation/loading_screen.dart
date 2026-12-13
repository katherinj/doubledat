import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/theme/dd_typography.dart';
import '../../../core/widgets/dd_logo.dart';
import '../../../l10n/app_localizations.dart';
import '../data/profile_repository.dart';

/// Shown while sign-in state or the profile loads; offers a retry if loading fails.
class LoadingScreen extends ConsumerWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(myProfileProvider);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(DdSpace.s6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const DdLogo(),
                const SizedBox(height: DdSpace.s6),
                if (profile case AsyncError(:final error, isLoading: false)) ...[
                  Text(
                    failureMessage(l10n, error is Failure ? error : const UnknownFailure()),
                    style: DdText.bodyText,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: DdSpace.s4),
                  OutlinedButton(onPressed: () => ref.invalidate(myProfileProvider), child: Text(l10n.tryAgain)),
                ] else
                  CircularProgressIndicator(semanticsLabel: l10n.loading),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
