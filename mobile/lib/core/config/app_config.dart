/// Build-time configuration passed with `--dart-define` (see docs/INSTALLATION.md).
///
/// Development defaults point the Android emulator at the host machine (10.0.2.2) where the
/// API and the Firebase Auth emulator run. A production build must pass real values and an
/// empty AUTH_EMULATOR_HOST; [AppConfig.validate] refuses an emulator in production.
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.authEmulatorHost,
    required this.firebaseApiKey,
  });

  final String environment;
  final String apiBaseUrl;
  final String authEmulatorHost;
  final String firebaseApiKey;

  bool get isProduction => environment == 'production';
  bool get usesAuthEmulator => authEmulatorHost.isNotEmpty;

  static const AppConfig fromEnvironment = AppConfig(
    environment: String.fromEnvironment('APP_ENV', defaultValue: 'development'),
    apiBaseUrl: String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:8081/api/v1'),
    authEmulatorHost: String.fromEnvironment('AUTH_EMULATOR_HOST', defaultValue: '10.0.2.2:9099'),
    // Emulator accepts any key; production keys come from the Firebase console (not a secret,
    // but still never hard-coded here).
    firebaseApiKey: String.fromEnvironment('FIREBASE_API_KEY', defaultValue: 'demo-api-key'),
  );

  void validate() {
    if (isProduction && usesAuthEmulator) {
      throw StateError('Production build must not use the Firebase Auth emulator.');
    }
    if (isProduction && !apiBaseUrl.startsWith('https://')) {
      throw StateError('Production API must use HTTPS.');
    }
  }

  String get identityToolkitBase => usesAuthEmulator
      ? 'http://$authEmulatorHost/identitytoolkit.googleapis.com/v1'
      : 'https://identitytoolkit.googleapis.com/v1';

  String get secureTokenBase =>
      usesAuthEmulator ? 'http://$authEmulatorHost/securetoken.googleapis.com/v1' : 'https://securetoken.googleapis.com/v1';
}
