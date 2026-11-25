import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'env.dart';

/// Connects to Supabase if the build was given a URL and key.
/// Returns false (and the app runs in demo mode) when it was not.
Future<bool> initSupabase() async {
  if (!Env.isConfigured) {
    debugPrint('Supabase not configured: running without a backend.');
    return false;
  }
  await Supabase.initialize(url: Env.supabaseUrl, publishableKey: Env.supabasePublishableKey);
  return true;
}
