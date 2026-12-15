import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/env.dart';
import 'core/storage/secure_session_storage.dart';
import 'core/telemetry/analytics.dart';
import 'core/telemetry/crash_reports.dart';
import 'core/telemetry/error_observer.dart';
import 'features/attestation/data/device_check.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!Env.isConfigured) {
    throw StateError('Missing Supabase config. Run with --dart-define-from-file=.env.local.json (see README).');
  }
  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabasePublishableKey,
    authOptions: FlutterAuthClientOptions(localStorage: SecureSessionStorage()),
  );
  await startDeviceCheck();
  if (Env.analyticsOn) {
    await Posthog().setup(PostHogAnalytics.config());
  }

  void run() => runApp(const ProviderScope(observers: [ErrorObserver()], child: DoubleDatApp()));

  if (!Env.crashReportsOn) {
    run();
    return;
  }
  sendReportsToSentry();
  await SentryFlutter.init(configureCrashReports, appRunner: run);
}
