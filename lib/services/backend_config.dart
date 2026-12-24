import 'package:supabase_flutter/supabase_flutter.dart';

/// Konfigurasi backend Supabase via `--dart-define`:
/// flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co --dart-define=SUPABASE_ANON_KEY=...
class BackendConfig {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isSupabaseConfigured =>
      supabaseUrl.trim().isNotEmpty && supabaseAnonKey.trim().isNotEmpty;

  static bool _initialized = false;

  static bool get isSupabaseReady => _initialized && isSupabaseConfigured;

  static Future<void> initSupabaseIfConfigured() async {
    if (!isSupabaseConfigured || _initialized) return;
    await Supabase.initialize(
      url: supabaseUrl.trim(),
      publishableKey: supabaseAnonKey.trim(),
    );
    _initialized = true;
  }

  static SupabaseClient? get clientOrNull =>
      isSupabaseReady ? Supabase.instance.client : null;
}
