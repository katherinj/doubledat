import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/failure.dart';
import '../data/device_location.dart';
import '../data/discovery_settings_repository.dart';
import '../data/location_sharing.dart';

part 'discover_location_controller.g.dart';

/// What Discover needs before it can show duos.
enum DiscoverLocationState {
  /// The server has a location for me.
  ready,

  /// Not shared yet, or the person stopped sharing it.
  notShared,

  /// Location is blocked for the app in the phone's settings.
  blocked,

  /// Location is off for the whole phone.
  servicesOff,
}

@riverpod
class DiscoverLocation extends _$DiscoverLocation {
  @override
  Future<DiscoverLocationState> build() async {
    final sharing = ref.watch(locationSharingProvider);
    final device = ref.watch(deviceLocationProvider);
    // Not selectAsync: it wraps errors, which would hide a typed Failure from the screen.
    final settings = await ref.watch(discoverySettingsProvider.future);
    if (settings.hasLocation) {
      await sharing.refreshOnOpen();
      return DiscoverLocationState.ready;
    }
    return _stateFor(await device.access());
  }

  /// Shares the location, asking for permission if needed. Returns the failure to show, or null.
  Future<Failure?> share() async {
    try {
      final access = await ref.read(locationSharingProvider).share();
      if (!ref.mounted) return null;
      if (access == LocationAccess.allowed) {
        ref.invalidate(discoverySettingsProvider);
      } else {
        state = AsyncData(_stateFor(access));
      }
      return null;
    } on Failure catch (failure) {
      return failure;
    }
  }

  static DiscoverLocationState _stateFor(LocationAccess access) => switch (access) {
    // Allowed on the phone but nothing stored: the person still chooses to share.
    LocationAccess.allowed || LocationAccess.askable => DiscoverLocationState.notShared,
    LocationAccess.blocked => DiscoverLocationState.blocked,
    LocationAccess.servicesOff => DiscoverLocationState.servicesOff,
  };
}
