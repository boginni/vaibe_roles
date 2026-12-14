import 'dart:convert';

import 'package:app_template/src/external/datasources/migrating_auth_session_datasource.dart';
import 'package:dio/dio.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:firebase_auth_adapter/firebase_auth_adapter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  late SharedPreferencesAsync preferences;
  late MigratingAuthSessionDatasource datasource;

  Future<void> saveOldSession(String email) {
    return preferences.setString(
      MigratingAuthSessionDatasource.oldStorageKey,
      jsonEncode({
        'uid': 'ana',
        'email': email,
        'idToken': 'token',
        'refreshToken': 'refresh',
        'expiresAt': DateTime.utc(2100).toIso8601String(),
      }),
    );
  }

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    preferences = SharedPreferencesAsync();
    datasource = MigratingAuthSessionDatasource(
      preferences,
      PreferencesAuthSessionDatasource(preferences),
    );
  });

  for (final email in ['', 'ana@example.com']) {
    test(
      'given a session saved before feature_auth with email "$email" '
      'when the new auth reads it '
      'then the same user is still signed in',
      () async {
        await saveOldSession(email);
        final auth = createFirebaseAuthAdapter(
          Dio(),
          datasource,
          settings: const FirebaseAuthSettingsEntity(apiKey: 'key'),
        );

        final user = (await auth.session.currentUser()).success;
        final token = (await auth.session.accessToken()).success;

        expect(user?.id, 'ana');
        expect(user?.email, email);
        expect(user?.isGuest, email.isEmpty);
        expect(token, 'token');
        expect(
          await preferences.getString(
            MigratingAuthSessionDatasource.oldStorageKey,
          ),
          isNull,
        );
      },
    );
  }

  test(
    'given an old session '
    'when signing out '
    'then it does not come back',
    () async {
      await saveOldSession('');

      await datasource.delete();

      expect(await datasource.read(), isNull);
    },
  );
}
