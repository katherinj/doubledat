import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/router/opening_beat.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/theme/dd_sticker.dart';
import '../../../core/theme/dd_typography.dart';
import '../../../core/widgets/sticker/dd_heart_badge.dart';
import '../../../core/widgets/sticker/dd_sticker_button.dart';
import '../../../l10n/app_localizations.dart';
import '../data/profile_repository.dart';

/// The splash: shown while sign-in state or the profile loads; offers a retry if loading fails.
/// When the app opens it stays for at least one full heartbeat. Its blue matches the native launch screens, so opening the app looks like one screen.
class LoadingScreen extends ConsumerWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final failure = switch (ref.watch(myProfileProvider)) {
      AsyncError(:final error, isLoading: false) => error is Failure ? error : const UnknownFailure(),
      _ => null,
    };
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: DdSticker.blue,
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(DdSpace.s6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  image: true,
                  label: failure == null ? l10n.loading : l10n.appName,
                  child: DdHeartBadge(
                    size: DdSticker.splashBadge,
                    beating: failure == null,
                    onBeat: ref.read(openingBeatProvider.notifier).finish,
                  ),
                ),
                if (failure != null) ...[
                  const SizedBox(height: DdSpace.s6),
                  Text(
                    failureMessage(l10n, failure),
                    style: DdText.bodyText.copyWith(color: DdSticker.onBlue),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: DdSpace.s5),
                  DdStickerButton.secondary(label: l10n.tryAgain, onPressed: () => ref.invalidate(myProfileProvider)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
