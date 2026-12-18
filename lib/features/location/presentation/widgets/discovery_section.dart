import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_messages.dart';
import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../safety/presentation/confirm_dialog.dart';
import '../../data/discovery_settings_repository.dart';
import '../distance_sheet.dart';

/// The Discover rows on Me: how far to look, and stop using my location.
class DiscoverySection extends ConsumerStatefulWidget {
  const DiscoverySection({super.key});

  @override
  ConsumerState<DiscoverySection> createState() => _DiscoverySectionState();
}

class _DiscoverySectionState extends ConsumerState<DiscoverySection> {
  bool _stopping = false;

  Future<void> _stop() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await confirmDestructive(
      context,
      title: l10n.stopLocationTitle,
      body: l10n.stopLocationBody,
      confirm: l10n.stopLocationConfirm,
    );
    if (!confirmed || !mounted) return;
    setState(() => _stopping = true);
    try {
      await ref.read(discoverySettingsRepositoryProvider).clearLocation();
      if (mounted) ref.invalidate(discoverySettingsProvider);
      messenger.showSnackBar(SnackBar(content: Text(l10n.stopLocationDone)));
    } on Failure catch (failure) {
      messenger.showSnackBar(SnackBar(content: Text(failureMessage(l10n, failure))));
    } finally {
      if (mounted) setState(() => _stopping = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(discoverySettingsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.tabDiscover.toUpperCase(), style: DdText.label.copyWith(color: DdColors.inkMuted)),
        ),
        const SizedBox(height: DdSpace.s2),
        ...switch (settings) {
          AsyncValue(:final value?) => [
            _Row(
              title: l10n.meDistance,
              subtitle: l10n.distanceUpTo(value.maxDistanceMiles),
              trailing: const Icon(Icons.chevron_right, color: DdColors.ink),
              onTap: () => changeDistance(context, ref, current: value.maxDistanceMiles),
            ),
            if (value.hasLocation) ...[
              const SizedBox(height: DdSpace.s2),
              _Row(title: l10n.meStopLocation, subtitle: l10n.meStopLocationHint, onTap: _stopping ? null : _stop),
            ],
          ],
          AsyncError(isLoading: false) => [
            _Row(
              title: l10n.meDistance,
              subtitle: l10n.meDiscoveryRetry,
              trailing: const Icon(Icons.refresh, color: DdColors.ink),
              onTap: () => ref.invalidate(discoverySettingsProvider),
            ),
          ],
          _ => [_Row(title: l10n.meDistance, subtitle: l10n.loading)],
        },
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.title, required this.subtitle, this.trailing, this.onTap});

  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    // Its own Material, so the tile's background moves with it when rows above change height.
    type: MaterialType.transparency,
    child: ListTile(
      tileColor: DdColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DdRadius.md)),
      minTileHeight: DdSize.minTouch,
      title: Text(title, style: DdText.title),
      subtitle: Text(subtitle, style: DdText.caption),
      trailing: trailing,
      onTap: onTap,
    ),
  );
}
