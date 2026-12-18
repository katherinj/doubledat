import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/theme/dd_colors.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/theme/dd_typography.dart';
import '../../../l10n/app_localizations.dart';
import '../../safety/presentation/widgets/report_controls.dart';
import '../data/discovery_settings_repository.dart';
import '../domain/discovery_settings.dart';

/// Lets the person pick how far Discover looks, and saves it. Discover reloads by itself.
Future<void> changeDistance(BuildContext context, WidgetRef ref, {required int current}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final miles = await showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // Over the whole screen, tab bar included, not just the tab it was opened from.
    useRootNavigator: true,
    showDragHandle: true,
    backgroundColor: DdColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(DdRadius.sheet))),
    builder: (context) => _DistanceSheet(current: current),
  );
  if (miles == null || miles == current) return;
  try {
    await container.read(discoverySettingsRepositoryProvider).setMaxDistance(miles);
    container.invalidate(discoverySettingsProvider);
  } on Failure catch (failure) {
    messenger.showSnackBar(SnackBar(content: Text(failureMessage(l10n, failure))));
  }
}

class _DistanceSheet extends StatelessWidget {
  const _DistanceSheet({required this.current});

  final int current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(DdSpace.s5, 0, DdSpace.s5, DdSpace.s6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(l10n.distanceTitle, style: DdText.h3)),
          const SizedBox(height: DdSpace.s3),
          for (final miles in distanceChoices)
            ReasonRow(
              label: l10n.distanceUpTo(miles),
              selected: miles == current,
              onTap: () => Navigator.of(context).pop(miles),
            ),
        ],
      ),
    );
  }
}
