/// Supabase sozlamalari.
///
/// Qiymatlar yig'ish paytida beriladi:
///   flutter build apk --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
/// CI'da ular GitHub repozitoriy o'zgaruvchilaridan (Settings → Variables) olinadi.
/// Publishable/anon kalit ochiq kalit: ma'lumotlarni RLS qoidalari himoya qiladi.
class AppConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isConfigured => supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
