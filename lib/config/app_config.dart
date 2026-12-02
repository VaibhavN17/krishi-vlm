/// Admin-configured backend endpoints and API credentials.
///
/// Configured directly in code or at build time via `--dart-define`:
///   flutter build apk --release \
///     --dart-define=GEMINI_API_KEY=... \
///     --dart-define=REMOTE_DB_URL=... \
///     --dart-define=REMOTE_DB_API_KEY=... \
///     --dart-define=REMOTE_DB_PROVIDER=auto
///
/// Not exposed or editable inside the end-user mobile UI.
class AppConfig {
  const AppConfig._();

  static const String geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );

  static const String geminiModel = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-2.5-flash',
  );

  static const String remoteDatabaseUrl = String.fromEnvironment(
    'REMOTE_DB_URL',
    defaultValue: '',
  );

  static const String remoteDatabaseApiKey = String.fromEnvironment(
    'REMOTE_DB_API_KEY',
    defaultValue: '',
  );

  /// `'auto'`, `'firebase_rtdb'`, `'supabase'`, or `'custom_rest'`.
  static const String remoteDatabaseProvider = String.fromEnvironment(
    'REMOTE_DB_PROVIDER',
    defaultValue: 'auto',
  );

  static bool get hasGeminiKey => geminiApiKey.trim().isNotEmpty;
  static bool get hasRemoteDatabase => remoteDatabaseUrl.trim().isNotEmpty;
}
