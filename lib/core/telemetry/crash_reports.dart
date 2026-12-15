import 'package:sentry_flutter/sentry_flutter.dart';

import '../config/env.dart';
import 'error_reporter.dart';
import 'scrub.dart';

/// Privacy settings for Sentry (DD-TDD-001 section 12): no personal data, screenshots, view hierarchy, session
/// replay, breadcrumbs or performance tracing. Every event passes through [scrubEvent] first.
void configureCrashReports(SentryFlutterOptions options) {
  options
    ..dsn = Env.sentryDsn
    ..environment = Env.appEnv
    ..sendDefaultPii = false
    ..attachScreenshot = false
    ..attachViewHierarchy = false
    ..maxBreadcrumbs = 0
    ..beforeBreadcrumb = ((_, _) => null)
    ..enableAutoNativeBreadcrumbs = false
    ..enableUserInteractionBreadcrumbs = false
    ..captureFailedRequests = false
    ..tracesSampleRate = null
    ..beforeSend = ((event, _) => scrubEvent(event));
  options.replay
    ..sessionSampleRate = 0
    ..onErrorSampleRate = 0;
}

/// Sends errors reported by [ErrorReporter] to Sentry.
void sendReportsToSentry() {
  ErrorReporter.sink = (error, stackTrace) => Sentry.captureException(error, stackTrace: stackTrace);
}
