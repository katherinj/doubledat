import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

/// Whether this device may show our notifications.
enum PushPermission {
  /// The person hasn't been asked yet.
  notAsked,
  allowed,
  denied,
}

/// The device side of push: permission, FCM registration and the time zone. Wraps Firebase so the registration
/// logic can be tested without a device.
///
/// FCM addresses this device by its Firebase Installation ID (FID). Firebase deprecated the older registration
/// tokens on every platform, so the app opts in to FIDs (AndroidManifest.xml and Info.plist). The server stores the
/// FID in `private.device_tokens.token`; FCM's `message.token` field accepts FIDs while both are supported.
abstract interface class PushMessaging {
  Future<PushPermission> permission();

  /// Shows the system prompt. iOS only shows it once; later calls return the saved answer.
  Future<PushPermission> ask();

  /// This device's FID each time FCM registers it: after [register], at launch, and when the FID changes.
  Stream<String> registrations();

  /// Asks FCM to register this device. The FID arrives on [registrations].
  Future<void> register();

  /// Stops FCM delivering to this device until the next [register].
  Future<void> unregister();

  /// The device's IANA time zone, such as `America/New_York`. The server holds like and veto pushes during the
  /// night in this zone (DD-TDD-001 section 8).
  Future<String> timeZone();
}

class FirebasePushMessaging implements PushMessaging {
  FirebasePushMessaging(this._messaging);

  final FirebaseMessaging _messaging;

  /// How long to give iOS to hand over the APNs token, which FCM needs before it can register.
  static const _apnsWait = Duration(seconds: 3);

  @override
  Future<PushPermission> permission() async => _map((await _messaging.getNotificationSettings()).authorizationStatus);

  @override
  Future<PushPermission> ask() async => _map((await _messaging.requestPermission()).authorizationStatus);

  @override
  Stream<String> registrations() => _messaging.onRegistered;

  @override
  Future<void> register() async {
    // On iOS, FCM fails until APNs has given the app its token, which can take a moment after the first launch.
    // If it's still missing, FCM registers on its own once it arrives, and the FID comes through registrations().
    if (defaultTargetPlatform == TargetPlatform.iOS && await _messaging.getAPNSToken() == null) {
      await Future<void>.delayed(_apnsWait);
      if (await _messaging.getAPNSToken() == null) return;
    }
    await _messaging.register();
  }

  @override
  Future<void> unregister() => _messaging.unregister();

  @override
  Future<String> timeZone() async => (await FlutterTimezone.getLocalTimezone()).identifier;

  static PushPermission _map(AuthorizationStatus status) => switch (status) {
    AuthorizationStatus.authorized || AuthorizationStatus.provisional => PushPermission.allowed,
    AuthorizationStatus.denied || AuthorizationStatus.deniedPermanently => PushPermission.denied,
    AuthorizationStatus.notDetermined => PushPermission.notAsked,
  };
}
