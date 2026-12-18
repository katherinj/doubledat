import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../../../core/telemetry/error_reporter.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/discovery_settings.dart';
import 'device_location.dart';

part 'discovery_settings_repository.g.dart';

/// My location and distance on the server (DD-TDD-001 section 7).
abstract interface class DiscoverySettingsRepository {
  Future<DiscoverySettings> fetch();

  /// Saves where I am (`update_location`). False when the last change was under 15 minutes ago: nothing is saved.
  Future<bool> updateLocation(Coordinates coordinates);

  /// Deletes my stored location (`clear_location`).
  Future<void> clearLocation();

  /// Sets how far Discover looks (`set_max_distance`): one of [distanceChoices].
  Future<void> setMaxDistance(int miles);
}

class SupabaseDiscoverySettingsRepository implements DiscoverySettingsRepository {
  SupabaseDiscoverySettingsRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<DiscoverySettings> fetch() => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>('my_discovery_settings');
    return switch (rows) {
      [final Map<dynamic, dynamic> row, ...] => DiscoverySettings.fromJson(Map<String, Object?>.from(row)),
      _ => const DiscoverySettings(),
    };
  });

  @override
  Future<bool> updateLocation(Coordinates coordinates) => _guard(
    () => _client.rpc<bool>(
      'update_location',
      params: {
        'p_latitude': roundCoordinate(coordinates.latitude),
        'p_longitude': roundCoordinate(coordinates.longitude),
      },
    ),
  );

  @override
  Future<void> clearLocation() => _guard(() => _client.rpc<void>('clear_location'));

  @override
  Future<void> setMaxDistance(int miles) =>
      _guard(() => _client.rpc<void>('set_max_distance', params: {'p_miles': miles}));

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PostgrestException catch (e) {
      throw e.code == '42501' ? const NotSignedInFailure() : unexpected(e);
    } on SocketException {
      throw const NetworkFailure();
    } on AuthException {
      throw const NotSignedInFailure();
    }
  }
}

/// Three decimal places, about 100 m. The server rounds too, but a finer location never leaves the device.
double roundCoordinate(double degrees) => (degrees * 1000).round() / 1000;

@Riverpod(keepAlive: true)
DiscoverySettingsRepository discoverySettingsRepository(Ref ref) =>
    SupabaseDiscoverySettingsRepository(Supabase.instance.client);

/// My Discover settings; the defaults when signed out.
@riverpod
Future<DiscoverySettings> discoverySettings(Ref ref) async {
  final repository = ref.watch(discoverySettingsRepositoryProvider);
  final userId = await ref.watch(currentUserIdProvider.future);
  return userId == null ? const DiscoverySettings() : repository.fetch();
}
