import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/failure.dart';
import '../../auth/data/auth_repository.dart';
import 'device_location.dart';
import 'discovery_settings_repository.dart';

part 'location_sharing.g.dart';

/// Reads the device's location and saves it, when the person asks to or has already agreed to.
class LocationSharing {
  LocationSharing(this._device, this._settings);

  final DeviceLocation _device;
  final DiscoverySettingsRepository _settings;

  static const _shareLimit = Duration(seconds: 15);

  /// Short, because Discover waits for it on opening.
  static const _refreshLimit = Duration(seconds: 4);

  bool _savedSinceLaunch = false;

  /// Asks for permission if needed, then saves the location. Anything but [LocationAccess.allowed] means nothing
  /// was saved. Throws a [Failure] if the location couldn't be found or saved.
  Future<LocationAccess> share() async {
    var access = await _device.access();
    if (access == LocationAccess.askable) access = await _device.ask();
    if (access != LocationAccess.allowed) return access;
    final saved = await _settings.updateLocation(await _device.current(timeLimit: _shareLimit));
    if (!saved) throw const LocationFailure(LocationProblem.tooSoon);
    _savedSinceLaunch = true;
    return access;
  }

  /// Brings an already shared location up to date, without ever asking. The stored one keeps working if this
  /// fails, so failures are ignored.
  Future<void> refresh() async {
    try {
      if (await _device.access() != LocationAccess.allowed) return;
      await _settings.updateLocation(await _device.current(timeLimit: _refreshLimit));
      _savedSinceLaunch = true;
    } on Failure {
      return;
    }
  }

  /// [refresh], the first time Discover opens after a launch or sign-in.
  Future<void> refreshOnOpen() async {
    if (!_savedSinceLaunch) await refresh();
  }
}

@Riverpod(keepAlive: true)
LocationSharing locationSharing(Ref ref) {
  // Starts over for each person who signs in.
  ref.watch(currentUserIdProvider);
  return LocationSharing(ref.watch(deviceLocationProvider), ref.watch(discoverySettingsRepositoryProvider));
}
