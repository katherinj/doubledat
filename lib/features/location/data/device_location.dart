import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/failure.dart';
import '../../../core/telemetry/error_reporter.dart';

part 'device_location.g.dart';

/// Whether the app may read this device's location.
enum LocationAccess {
  allowed,

  /// Asking shows the system prompt. Android also reports this after a permanent no, until we ask again.
  askable,

  /// The person said no, and only the phone's settings can change that.
  blocked,

  /// Location is off for the whole phone.
  servicesOff,
}

typedef Coordinates = ({double latitude, double longitude});

/// The device side of location: permission and one approximate reading at a time, only while the app is open.
/// Wraps the plugin so the rest can be tested without a device.
///
/// Approximate by configuration: Android asks only for `ACCESS_COARSE_LOCATION`, and iOS sets
/// `NSLocationDefaultAccuracyReduced`.
abstract interface class DeviceLocation {
  Future<LocationAccess> access();

  /// Shows the system prompt if it can still be shown.
  Future<LocationAccess> ask();

  /// Where the device is. Throws a [LocationFailure] if that can't be found within [timeLimit].
  Future<Coordinates> current({required Duration timeLimit});

  /// Opens the phone's settings where [access] can be changed.
  Future<void> openSettings(LocationAccess access);
}

class SystemDeviceLocation implements DeviceLocation {
  const SystemDeviceLocation();

  @override
  Future<LocationAccess> access() => _guard(() => _access(Geolocator.checkPermission));

  @override
  Future<LocationAccess> ask() => _guard(() => _access(Geolocator.requestPermission));

  @override
  Future<Coordinates> current({required Duration timeLimit}) => _guard(() async {
    final position = await Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(accuracy: LocationAccuracy.low, timeLimit: timeLimit),
    );
    return (latitude: position.latitude, longitude: position.longitude);
  });

  @override
  Future<void> openSettings(LocationAccess access) => _guard(
    () => access == LocationAccess.servicesOff ? Geolocator.openLocationSettings() : Geolocator.openAppSettings(),
  );

  Future<LocationAccess> _access(Future<LocationPermission> Function() permission) async {
    if (!await Geolocator.isLocationServiceEnabled()) return LocationAccess.servicesOff;
    return switch (await permission()) {
      LocationPermission.whileInUse || LocationPermission.always => LocationAccess.allowed,
      LocationPermission.denied || LocationPermission.unableToDetermine => LocationAccess.askable,
      LocationPermission.deniedForever => LocationAccess.blocked,
    };
  }

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on TimeoutException {
      throw const LocationFailure(LocationProblem.unavailable);
    } on LocationServiceDisabledException {
      throw const LocationFailure(LocationProblem.unavailable);
    } on PermissionDeniedException {
      throw const LocationFailure(LocationProblem.unavailable);
    } on PositionUpdateException {
      throw const LocationFailure(LocationProblem.unavailable);
    } on Exception catch (e) {
      throw unexpected(e);
    }
  }
}

@Riverpod(keepAlive: true)
DeviceLocation deviceLocation(Ref ref) => const SystemDeviceLocation();
