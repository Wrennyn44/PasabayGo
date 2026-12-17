import 'package:supabase_flutter/supabase_flutter.dart';

/// Centralizes Supabase initialization and client access across Customer,
/// Rider, and Admin entrypoints.
class SupabaseService {
  SupabaseService._();

  static const String supabaseUrl = 'https://gyorcyktydbukqlvcbjv.supabase.co';
  static const String supabasePublishableKey =
      'sb_publishable_Gmo01Me5CSowp2QDWJhgWQ_ziu_BPLZ';

  /// Toggle to `false` to force local in-memory mock mode even when
  /// Supabase is initialized.
  static const bool useSupabase = true;

  static bool _initialized = false;

  static bool get isInitialized => _initialized;

  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> initialize() async {
    if (_initialized) return;
    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabasePublishableKey,
    );
    _initialized = true;
  }
}
