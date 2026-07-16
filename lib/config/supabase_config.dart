/// Supabase configuration for ResearchTech app.

class SupabaseConfig {
  /// Your Supabase project URL
  static const String supabaseUrl = 'https://bfkcjlqkmszgqftwoiux.supabase.co';

  /// Your Supabase anonymous/public key
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJma2NqbHFrbXN6Z3FmdHdvaXV4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyMDUwNzIsImV4cCI6MjA5OTc4MTA3Mn0.Yz7CSHwwv7g8Or_-IUz9uL5FSsCfNWHatpDbzQPhJhs';

  /// Check if credentials are configured
  static bool get isConfigured =>
      supabaseUrl.isNotEmpty &&
      supabaseAnonKey.isNotEmpty &&
      !supabaseUrl.contains('YOUR_');
}
