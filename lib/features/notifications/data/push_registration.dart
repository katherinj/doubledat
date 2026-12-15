import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
import '../../../core/errors/failure.dart';
import '../../../core/telemetry/error_reporter.dart';
import 'push_messaging.dart';

part 'push_registration.g.dart';

/// Tells the server where to send my pushes (`register_device` / `unregister_device`, DD-TDD-001 section 8).
/// The device is addressed by its Firebase Installation ID (see [PushMessaging]). Push is a nice-to-have: nothing
/// here throws, so a failure never blocks a screen or sign-out.
abstract interface class PushRegistration {
  /// Registers this device when notifications are allowed. With [askIfNotAsked], first shows the system prompt to
  /// someone who hasn't answered it yet.
  Future<void> sync({required bool askIfNotAsked});

  /// Forgets this device on the server and stops FCM delivering to it, before signing out, so a shared phone stops
  /// getting the last person's pushes.
  Future<void> unregister();
}

/// The server side: the two RPCs.
abstract interface class DeviceTokenStore {
  /// Throws a [Failure].
  Future<void> register({required String token, required String platform, required String timeZone});

  /// Throws a [Failure].
  Future<void> unregister(String token);
}

class SupabaseDeviceTokenStore implements DeviceTokenStore {
  SupabaseDeviceTokenStore(this._client);

  final SupabaseClient _client;

  @override
  Future<void> register({required String token, required String platform, required String timeZone}) => _guard(
    () => _client.rpc<void>(
      'register_device',
      params: {'p_token': token, 'p_platform': platform, 'p_time_zone': timeZone},
    ),
  );

  @override
  Future<void> unregister(String token) =>
      _guard(() => _client.rpc<void>('unregister_device', params: {'p_token': token}));

  Future<void> _guard(Future<void> Function() call) async {
    try {
      await call();
    } on PostgrestException catch (e) {
      throw mapDeviceTokenError(e);
    } on SocketException {
      throw const NetworkFailure();
    } on AuthException {
      throw const NotSignedInFailure();
    }
  }
}

/// Converts a register or unregister error into a typed failure. The codes are the ones `register_device` raises
/// in supabase/migrations/20261218000000_notifications.sql. The message is never read: it could hold the token.
Failure mapDeviceTokenError(PostgrestException e) => switch (e.code) {
  '42501' => const NotSignedInFailure(),
  '54000' => const TooManyRequestsFailure(),
  _ => unexpected(PostgrestException(message: 'device token rpc failed', code: e.code)),
};

class DevicePushRegistration implements PushRegistration {
  DevicePushRegistration({
    required this._messaging,
    required this._store,
    required this._platform,
    this.unregisterTimeout = const Duration(seconds: 5),
  });

  final PushMessaging _messaging;
  final DeviceTokenStore _store;
  final String _platform;

  /// The FID FCM last gave this launch, and what was last sent to the server, so repeat syncs (every time duos
  /// reload) don't call FCM or the server again. The server limits registrations to 50 a day.
  String? _fid;
  String? _registeredToken;
  String? _registeredTimeZone;
  StreamSubscription<String>? _registrations;

  /// How long sign-out waits for the server before going ahead anyway.
  final Duration unregisterTimeout;

  @override
  Future<void> sync({required bool askIfNotAsked}) => _quietly(() async {
    var permission = await _messaging.permission();
    if (permission == PushPermission.notAsked && askIfNotAsked) permission = await _messaging.ask();
    if (permission != PushPermission.allowed) return;

    _registrations ??= _messaging.registrations().listen((fid) => _quietly(() => _register(fid)));
    final fid = _fid;
    if (fid == null) {
      // The FID arrives on registrations(), which sends it to the server.
      await _messaging.register();
    } else {
      // Already registered with FCM this launch: only the server may need it again (a new time zone, or a
      // failed call last time).
      await _register(fid);
    }
  });

  Future<void> _register(String fid) async {
    _fid = fid;
    final timeZone = await _messaging.timeZone();
    if (fid == _registeredToken && timeZone == _registeredTimeZone) return;
    await _store.register(token: fid, platform: _platform, timeZone: timeZone);
    _registeredToken = fid;
    _registeredTimeZone = timeZone;
  }

  @override
  Future<void> unregister() => _quietly(() async {
    await _registrations?.cancel();
    _registrations = null;
    final token = _registeredToken;
    _fid = null;
    _registeredToken = null;
    _registeredTimeZone = null;
    if (token == null) return;
    try {
      await _store.unregister(token).timeout(unregisterTimeout);
    } finally {
      // Even if the server call failed, FCM stops delivering to this device, so the last person's pushes can't
      // show here; push-dispatch removes the row the first time FCM reports it unregistered.
      await _messaging.unregister();
    }
  });

  /// Runs [call] and swallows every error. Expected ones (no network, signed out, limit reached) are dropped; the
  /// rest are reported without the token.
  Future<void> _quietly(Future<void> Function() call) async {
    try {
      await call();
    } on Failure {
      // Already reported by unexpected() if it was a bug.
    } on TimeoutException {
      // Slow network on sign-out: the token is deleted on the device anyway.
    } on SocketException {
      // Offline: try again next launch.
    } on FirebaseException catch (e) {
      ErrorReporter.report(FirebaseException(plugin: e.plugin, code: e.code));
    } on Object catch (e) {
      // Only the type: the message could include the token.
      ErrorReporter.report(StateError('push registration failed: ${e.runtimeType}'));
    }
  }
}

/// Push needs Firebase, which is only set up when its env values are present (see startDeviceCheck), and a phone.
class SkippedPushRegistration implements PushRegistration {
  const SkippedPushRegistration();

  @override
  Future<void> sync({required bool askIfNotAsked}) async {}

  @override
  Future<void> unregister() async {}
}

@Riverpod(keepAlive: true)
PushRegistration pushRegistration(Ref ref) {
  final platform = switch (defaultTargetPlatform) {
    TargetPlatform.iOS => 'ios',
    TargetPlatform.android => 'android',
    _ => null,
  };
  if (!Env.deviceCheckOn || platform == null || kIsWeb) return const SkippedPushRegistration();
  return DevicePushRegistration(
    messaging: FirebasePushMessaging(FirebaseMessaging.instance),
    store: SupabaseDeviceTokenStore(Supabase.instance.client),
    platform: platform,
  );
}
