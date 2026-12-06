final class Environment {
  const Environment._();

  static const bool isProduction = bool.fromEnvironment('IS_PRODUCTION');

  static const String githubToken = String.fromEnvironment('GITHUB_TOKEN');

  static const String faviconProxy = String.fromEnvironment(
    'FAVICON_PROXY',
    defaultValue: 'https://www.google.com/s2/favicons',
  );

  static const String firebaseProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
  );

  static const String firebaseApiKey = String.fromEnvironment(
    'FIREBASE_API_KEY',
  );

  static const String firestoreEmulatorHost = String.fromEnvironment(
    'FIRESTORE_EMULATOR_HOST',
  );

  static const String authEmulatorHost = String.fromEnvironment(
    'AUTH_EMULATOR_HOST',
  );

  static bool get isCloudConfigured =>
      firebaseProjectId.isNotEmpty && firebaseApiKey.isNotEmpty;

  static String get ciCommitBranch => '';

  static String get ciCommitShortSha => '';

  static String get ciBuildDate => '';
}
