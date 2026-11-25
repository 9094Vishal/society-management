/// Build-time settings, passed with --dart-define-from-file=env/dev.json.
/// Never put secret keys here: the Supabase publishable key is public by design and
/// all data access is enforced by row-level security in the database.
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
}
