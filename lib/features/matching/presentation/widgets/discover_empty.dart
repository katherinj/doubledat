import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/widgets/dd_message_state.dart';
import '../../../../core/widgets/dd_primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../location/data/discovery_settings_repository.dart';
import '../../../location/domain/discovery_settings.dart';
import '../../../location/presentation/distance_sheet.dart';

/// No duos left. Suggests looking farther, unless the distance is already the longest.
class DiscoverEmpty extends ConsumerWidget {
  const DiscoverEmpty({super.key, required this.onLookAgain});

  final VoidCallback onLookAgain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final miles = ref.watch(discoverySettingsProvider).value?.maxDistanceMiles;
    final canWiden = miles != null && miles < distanceChoices.last;
    return DdMessageState(
      title: l10n.discoverEmptyTitle,
      body: canWiden ? l10n.discoverEmptyWiden : l10n.discoverEmptyBody,
      action: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (canWiden) ...[
            DdPrimaryButton(
              label: l10n.discoverChangeDistance,
              onPressed: () => changeDistance(context, ref, current: miles),
            ),
            const SizedBox(height: DdSpace.s3),
          ],
          OutlinedButton(onPressed: onLookAgain, child: Text(l10n.discoverLookAgain)),
        ],
      ),
    );
  }
}
