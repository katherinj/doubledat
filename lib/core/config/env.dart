/// Build-time configuration, passed with `--dart-define-from-file=.env.local.json`.
/// Only public values belong here: the Supabase URL and publishable (anon) key.
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  static bool get isConfigured => supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
}
