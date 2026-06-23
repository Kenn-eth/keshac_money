import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Typed access to runtime configuration loaded from `.env`.
///
/// IMPORTANT: only publishable, client-safe keys belong here — the Supabase
/// publishable key (protected by RLS), the Mono public key, and the OneSignal
/// app id are all designed to ship in the client. Service-role/secret keys,
/// the Anthropic API key, and Termii credentials live in Supabase Edge
/// Function secrets and must never appear in this file or the bundle.
abstract final class Env {
  static String get supabaseUrl => _required('SUPABASE_URL');
  static String get supabasePublishableKey =>
      _required('SUPABASE_PUBLISHABLE_KEY');
  static String get monoPublicKey => _required('MONO_PUBLIC_KEY');

  static String get oneSignalAppId => _optional('ONESIGNAL_APP_ID');
  static String get sentryDsn => _optional('SENTRY_DSN');

  static String _required(String key) {
    final value = dotenv.env[key];
    if (value == null || value.isEmpty) {
      throw StateError(
        'Missing required env var "$key". '
        'Copy .env.example to .env and fill it in.',
      );
    }
    return value;
  }

  static String _optional(String key) => dotenv.env[key] ?? '';
}
