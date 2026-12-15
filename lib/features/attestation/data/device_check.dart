import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../../core/config/env.dart';

/// Starts Firebase App Check: App Attest on iOS (with DeviceCheck for older devices) and Play Integrity on Android
/// (DD-TDD-001 section 10). Firebase is set up from the env file, so no Firebase config files are committed.
/// Simulators and emulators can't pass either check: outside release builds they use the debug provider with
/// [Env.appCheckDebugToken] when one is set.
Future<void> startDeviceCheck() async {
  if (!Env.deviceCheckOn) return;
  final isIos = defaultTargetPlatform == TargetPlatform.iOS;
  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: Env.firebaseApiKey,
      appId: isIos ? Env.firebaseIosAppId : Env.firebaseAndroidAppId,
      messagingSenderId: Env.firebaseProjectNumber,
      projectId: Env.firebaseProjectId,
    ),
  );
  final useDebug = !kReleaseMode && Env.appCheckDebugToken.isNotEmpty;
  await FirebaseAppCheck.instance.activate(
    providerApple: useDebug
        ? const AppleDebugProvider(debugToken: Env.appCheckDebugToken)
        : const AppleAppAttestWithDeviceCheckFallbackProvider(),
    providerAndroid: useDebug
        ? const AndroidDebugProvider(debugToken: Env.appCheckDebugToken)
        : const AndroidPlayIntegrityProvider(),
  );
}
