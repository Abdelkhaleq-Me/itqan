/// Reads environment configuration passed via `--dart-define-from-file=env.json`
/// or individually via `--dart-define`.
abstract final class AppEnv {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  /// Returns true if all mandatory Supabase keys are configured.
  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  /// Validates environment configuration and throws an informative error if missing.
  static void validate() {
    if (!isConfigured) {
      throw StateError(
        'إعدادات البيئة غير مكتملة!\n'
        'يرجى تمرير ملف الإعدادات عند التشغيل:\n'
        'flutter run --dart-define-from-file=env.json\n'
        'انظر env.example.json للاطلاع على الحقول المطلوبة.',
      );
    }
  }
}
