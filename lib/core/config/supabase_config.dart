/// Supabase project configuration.
///
/// Uses `--dart-define` overrides when provided, falling back to the configured
/// project URL and publishable key.
class SupabaseConfig {
  SupabaseConfig._();

  static const String url = String.fromEnvironment(
    'NEXT_PUBLIC_SUPABASE_URL',
    defaultValue: 'https://esswpejsvpylhgtegrxz.supabase.co',
  );

  static const String publishableKey = String.fromEnvironment(
    'NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_QBDHR80ArV60tVxI7STm6w_S2ivE_MH',
  );
}
