class AppConfig {
  const AppConfig._();

  static const apiBaseUrl = String.fromEnvironment(
    'GOFATY_API_BASE_URL',
    defaultValue: 'https://api.gofaty.ma/',
  );

  static const locale = String.fromEnvironment(
    'GOFATY_LOCALE',
    defaultValue: 'fr',
  );

  static bool get isArabic => locale.toLowerCase().startsWith('ar');

  static bool get isReleaseUrlSecure =>
      Uri.tryParse(apiBaseUrl)?.scheme == 'https';
}
