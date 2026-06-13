/// إعدادات التطبيق والمفاتيح — تُمرَّر عند البناء عبر --dart-define
///
/// مثال بناء Google Play:
/// flutter build appbundle --release \
///   --dart-define=GEMINI_KEY=your_key_here
class AppConfig {
  // ─── مطلوب لتشغيل «عين أمبير» الحقيقي ───
  /// https://aistudio.google.com/apikey
  static const String geminiApiKey = String.fromEnvironment(
    'GEMINI_KEY',
    defaultValue: '',
  );

  static const String geminiModel = 'gemini-2.5-flash';

  // ─── مرحلة لاحقة: خادم أمبير (Supabase/Firebase) ───
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  // ─── مرحلة لاحقة: ربط انفرتر سحابي ───
  static const String solarmanAppId = String.fromEnvironment(
    'SOLARMAN_APP_ID',
    defaultValue: '',
  );

  static const String solarmanAppSecret = String.fromEnvironment(
    'SOLARMAN_APP_SECRET',
    defaultValue: '',
  );

  // ─── معلومات النشر ───
  static const String appName = 'أمبير';
  static const String packageId = 'com.ampere.app';
  static const String supportEmail = String.fromEnvironment(
    'SUPPORT_EMAIL',
    defaultValue: 'support@ampere.iq',
  );

  static const String privacyPolicyUrl = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
    defaultValue: '',
  );

  static bool get hasGeminiKey => geminiApiKey.isNotEmpty;
  static bool get hasBackend =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
  static bool get hasPrivacyPolicy => privacyPolicyUrl.isNotEmpty;
}
