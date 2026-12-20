class EnvironmentSettings {
  const EnvironmentSettings({
    this.isProduction = const bool.fromEnvironment('IS_PRODUCTION'),
    this.faviconProxy = const String.fromEnvironment(
      'FAVICON_PROXY',
      defaultValue: 'https://www.google.com/s2/favicons',
    ),
    this.firebaseProjectId = const String.fromEnvironment(
      'FIREBASE_PROJECT_ID',
    ),
    this.firebaseApiKey = const String.fromEnvironment('FIREBASE_API_KEY'),
    this.firestoreEmulatorHost = const String.fromEnvironment(
      'FIRESTORE_EMULATOR_HOST',
    ),
    this.authEmulatorHost = const String.fromEnvironment('AUTH_EMULATOR_HOST'),
  });

  final bool isProduction;
  final String faviconProxy;
  final String firebaseProjectId;
  final String firebaseApiKey;
  final String firestoreEmulatorHost;
  final String authEmulatorHost;
}
