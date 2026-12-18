import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_messages.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/widgets/dd_message_state.dart';
import '../../../../core/widgets/dd_primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/device_location.dart';
import '../../data/discovery_settings_repository.dart';
import '../../data/location_sharing.dart';
import '../discover_location_controller.dart';

/// Shows [child] once Discover has a location; until then, explains why it's needed and asks for it.
class DiscoverLocationGate extends ConsumerStatefulWidget {
  const DiscoverLocationGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<DiscoverLocationGate> createState() => _DiscoverLocationGateState();
}

class _DiscoverLocationGateState extends ConsumerState<DiscoverLocationGate> {
  late final AppLifecycleListener _lifecycle;
  bool _busy = false;
  bool _openedSettings = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// The system prompt also ends in a resume, so access is only checked again after a trip to the settings.
  void _onResume() {
    if (_openedSettings) {
      _openedSettings = false;
      ref.invalidate(discoverLocationProvider);
    } else if (ref.read(discoverLocationProvider).value == DiscoverLocationState.ready) {
      // For the next deck. The cards on screen stay as they are.
      unawaited(ref.read(locationSharingProvider).refresh());
    }
  }

  Future<void> _share() async {
    if (_busy) return;
    setState(() => _busy = true);
    _showFailure(await ref.read(discoverLocationProvider.notifier).share());
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _openSettings(LocationAccess access) async {
    _openedSettings = true;
    try {
      await ref.read(deviceLocationProvider).openSettings(access);
    } on Failure catch (failure) {
      _showFailure(failure);
    }
  }

  void _showFailure(Failure? failure) {
    if (failure == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(failureMessage(AppLocalizations.of(context), failure))));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (ref.watch(discoverLocationProvider)) {
      AsyncValue(value: DiscoverLocationState.ready) => widget.child,
      AsyncValue(value: DiscoverLocationState.notShared) => DdMessageState(
        title: l10n.locationShareTitle,
        body: l10n.locationShareBody,
        action: DdPrimaryButton(label: l10n.locationShareButton, loading: _busy, onPressed: _share),
      ),
      AsyncValue(value: DiscoverLocationState.blocked) => _settingsCard(
        title: l10n.locationBlockedTitle,
        body: l10n.locationBlockedBody,
        access: LocationAccess.blocked,
      ),
      AsyncValue(value: DiscoverLocationState.servicesOff) => _settingsCard(
        title: l10n.locationServicesOffTitle,
        body: l10n.locationServicesOffBody,
        access: LocationAccess.servicesOff,
      ),
      AsyncError(:final error, isLoading: false) => DdErrorState(
        error: error,
        onRetry: () => ref.invalidate(discoverySettingsProvider),
      ),
      _ => const DdLoadingState(),
    };
  }

  Widget _settingsCard({required String title, required String body, required LocationAccess access}) {
    final l10n = AppLocalizations.of(context);
    return DdMessageState(
      title: title,
      body: body,
      action: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DdPrimaryButton(label: l10n.locationOpenSettings, onPressed: () => _openSettings(access)),
          const SizedBox(height: DdSpace.s3),
          OutlinedButton(onPressed: _busy ? null : _share, child: Text(l10n.tryAgain)),
        ],
      ),
    );
  }
}
