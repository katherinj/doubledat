import 'dart:async';

import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/core/telemetry/error_reporter.dart';
import 'package:double_dat/features/notifications/data/push_messaging.dart';
import 'package:double_dat/features/notifications/data/push_registration.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FakePushMessaging implements PushMessaging {
  PushPermission current = PushPermission.notAsked;

  /// What the person taps when the prompt shows.
  PushPermission answer = PushPermission.allowed;

  /// The FID FCM hands out on register(); null while iOS waits for APNs.
  String? fid = 'fid-1';
  String zone = 'America/New_York';
  int asked = 0;
  int registers = 0;
  int unregisters = 0;
  final changes = StreamController<String>.broadcast();

  @override
  Future<PushPermission> permission() async => current;

  @override
  Future<PushPermission> ask() async {
    asked++;
    return current = answer;
  }

  @override
  Stream<String> registrations() => changes.stream;

  @override
  Future<void> register() async {
    registers++;
    final fid = this.fid;
    if (fid != null) changes.add(fid);
  }

  @override
  Future<void> unregister() async => unregisters++;

  @override
  Future<String> timeZone() async => zone;
}

class FakeDeviceTokenStore implements DeviceTokenStore {
  final registered = <({String token, String platform, String timeZone})>[];
  final unregistered = <String>[];
  Failure? nextFailure;
  Completer<void>? hangUnregister;

  @override
  Future<void> register({required String token, required String platform, required String timeZone}) async {
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) throw failure;
    registered.add((token: token, platform: platform, timeZone: timeZone));
  }

  @override
  Future<void> unregister(String token) async {
    await hangUnregister?.future;
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) throw failure;
    unregistered.add(token);
  }
}

void main() {
  late FakePushMessaging messaging;
  late FakeDeviceTokenStore store;
  late DevicePushRegistration push;

  setUp(() {
    messaging = FakePushMessaging();
    store = FakeDeviceTokenStore();
    push = DevicePushRegistration(messaging: messaging, store: store, platform: 'ios');
  });

  tearDown(() => messaging.changes.close());

  group('asking for permission', () {
    test('someone without a live duo is not asked and nothing is registered', () async {
      await sync(push, ask: false);
      expect(messaging.asked, 0);
      expect(store.registered, isEmpty);
    });

    test('someone with a live duo is asked, and their device is registered when they allow it', () async {
      await sync(push, ask: true);
      expect(messaging.asked, 1);
      expect(store.registered, [(token: 'fid-1', platform: 'ios', timeZone: 'America/New_York')]);
    });

    test('someone who says no is not registered', () async {
      messaging.answer = PushPermission.denied;
      await sync(push, ask: true);
      expect(store.registered, isEmpty);
    });

    test('someone who already answered is never asked again', () async {
      messaging.current = PushPermission.denied;
      await sync(push, ask: true);
      expect(messaging.asked, 0);
      expect(store.registered, isEmpty);
    });

    test('someone who already allowed it is registered on launch without a prompt', () async {
      messaging.current = PushPermission.allowed;
      await sync(push, ask: false);
      expect(messaging.asked, 0);
      expect(store.registered.single.token, 'fid-1');
    });
  });

  group('keeping the token current', () {
    setUp(() => messaging.current = PushPermission.allowed);

    test('repeat syncs register with FCM and the server once', () async {
      await sync(push, ask: false);
      await sync(push, ask: false);
      await sync(push, ask: true);
      expect(messaging.registers, 1);
      expect(store.registered, hasLength(1));
    });

    test('signing in again on the same phone registers the device for the new person', () async {
      await sync(push, ask: false);
      await push.unregister();
      await sync(push, ask: false);
      expect(store.registered.map((r) => r.token), ['fid-1', 'fid-1']);
    });

    test('a new time zone is sent again, so quiet hours follow the person when they travel', () async {
      await sync(push, ask: false);
      messaging.zone = 'Europe/Lisbon';
      await sync(push, ask: false);
      expect(store.registered.map((r) => r.timeZone), ['America/New_York', 'Europe/Lisbon']);
    });

    test('a new FID from FCM is registered', () async {
      await sync(push, ask: false);
      messaging.changes.add('fid-2');
      await pumpEventQueue();
      expect(store.registered.map((r) => r.token), ['fid-1', 'fid-2']);
    });

    test('with no FID yet (iOS before APNs answers), it registers the FID when it arrives', () async {
      messaging.fid = null;
      await sync(push, ask: false);
      expect(store.registered, isEmpty);
      messaging.changes.add('fid-late');
      await pumpEventQueue();
      expect(store.registered.single.token, 'fid-late');
    });

    test('a failed registration is tried again on the next sync', () async {
      store.nextFailure = const NetworkFailure();
      await sync(push, ask: false);
      expect(store.registered, isEmpty);
      await sync(push, ask: false);
      expect(store.registered, hasLength(1));
    });
  });

  group('signing out', () {
    setUp(() => messaging.current = PushPermission.allowed);

    test('forgets the device on the server and stops FCM delivering to it', () async {
      await sync(push, ask: false);
      await push.unregister();
      expect(store.unregistered, ['fid-1']);
      expect(messaging.unregisters, 1);
    });

    test('after sign-out, a new FID is not registered for the last person', () async {
      await sync(push, ask: false);
      await push.unregister();
      messaging.changes.add('fid-2');
      await pumpEventQueue();
      expect(store.registered, hasLength(1));
    });

    test('a device that was never registered calls nothing', () async {
      await push.unregister();
      expect(store.unregistered, isEmpty);
      expect(messaging.unregisters, 0);
    });

    test('a server error never blocks sign-out, and FCM still stops delivering', () async {
      await sync(push, ask: false);
      store.nextFailure = const NetworkFailure();
      await expectLater(push.unregister(), completes);
      expect(messaging.unregisters, 1);
    });

    test('a slow server never holds up sign-out for long', () async {
      push = DevicePushRegistration(
        messaging: messaging,
        store: store,
        platform: 'ios',
        unregisterTimeout: const Duration(milliseconds: 10),
      );
      await sync(push, ask: false);
      store.hangUnregister = Completer<void>();
      await expectLater(push.unregister(), completes);
      expect(messaging.unregisters, 1);
    });
  });

  group('server errors', () {
    test('a signed-out or profile-less caller maps to NotSignedInFailure', () {
      expect(mapDeviceTokenError(const PostgrestException(message: '', code: '42501')), isA<NotSignedInFailure>());
    });

    test('the daily registration limit maps to TooManyRequestsFailure', () {
      expect(mapDeviceTokenError(const PostgrestException(message: '', code: '54000')), isA<TooManyRequestsFailure>());
    });

    test('anything else is reported without the server message, which could hold the token', () {
      final reported = <Object>[];
      final previous = ErrorReporter.sink;
      ErrorReporter.sink = (error, _) => reported.add(error);
      addTearDown(() => ErrorReporter.sink = previous);

      final failure = mapDeviceTokenError(const PostgrestException(message: 'invalid device token-1', code: '22023'));

      expect(failure, isA<UnknownFailure>());
      expect(reported.single.toString(), isNot(contains('fid-1')));
    });
  });

  test('without Firebase configured, push is skipped', () async {
    const skipped = SkippedPushRegistration();
    await expectLater(skipped.sync(askIfNotAsked: true), completes);
    await expectLater(skipped.unregister(), completes);
  });
}

/// Syncs, then lets the FID FCM hands out reach the server.
Future<void> sync(PushRegistration push, {required bool ask}) async {
  await push.sync(askIfNotAsked: ask);
  await pumpEventQueue();
}
