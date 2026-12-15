/// Build-time configuration, passed with `--dart-define-from-file=.env.local.json`.
/// Only public values belong here: the Supabase URL and publishable (anon) key, and the Sentry DSN and PostHog
/// project key, which are public by design. Each telemetry tool is off when its value is empty.
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  /// local, staging or production. Tags crash reports and analytics.
  static const appEnv = String.fromEnvironment('APP_ENV', defaultValue: 'local');

  static const sentryDsn = String.fromEnvironment('SENTRY_DSN');
  static const posthogKey = String.fromEnvironment('POSTHOG_KEY');

  /// PostHog ingestion host, such as https://eu.i.posthog.com. Empty means the SDK default (US).
  static const posthogHost = String.fromEnvironment('POSTHOG_HOST');

  // Firebase App Check (device attestation). Public identifiers from the Firebase console, not secrets. When any is
  // empty, the app skips the device check and the server decides whether that is allowed.
  static const firebaseApiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const firebaseProjectId = String.fromEnvironment('FIREBASE_PROJECT_ID');

  /// The Firebase project number (Firebase calls it the messaging sender ID).
  static const firebaseProjectNumber = String.fromEnvironment('FIREBASE_PROJECT_NUMBER');
  static const firebaseIosAppId = String.fromEnvironment('FIREBASE_IOS_APP_ID');
  static const firebaseAndroidAppId = String.fromEnvironment('FIREBASE_ANDROID_APP_ID');

  /// A debug token registered in the Firebase console, for simulators and emulators on staging. Ignored in release
  /// builds. Keep it in the gitignored env file only.
  static const appCheckDebugToken = String.fromEnvironment('APP_CHECK_DEBUG_TOKEN');

  static bool get isConfigured => supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
  static bool get crashReportsOn => sentryDsn.isNotEmpty;
  static bool get analyticsOn => posthogKey.isNotEmpty;
  static bool get deviceCheckOn =>
      firebaseApiKey.isNotEmpty &&
      firebaseProjectId.isNotEmpty &&
      firebaseProjectNumber.isNotEmpty &&
      firebaseIosAppId.isNotEmpty &&
      firebaseAndroidAppId.isNotEmpty;
}
