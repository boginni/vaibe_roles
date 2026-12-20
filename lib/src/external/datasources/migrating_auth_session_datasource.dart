import 'dart:convert';

import 'package:feature_auth/feature_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A session store that still reads what came before [AuthSessionDatasource].
///
/// QUIRK: sessions saved before feature_auth have another shape. Without this,
/// guests would be signed out for good and lose their saved jobs.
class MigratingAuthSessionDatasource implements AuthSessionDatasource {
  const MigratingAuthSessionDatasource(
    this.preferences,
    this.current, {
    this.oldStorageKey = 'auth_session_v1',
  });

  final SharedPreferencesAsync preferences;
  final AuthSessionDatasource current;
  final String oldStorageKey;

  @override
  Future<String?> read() async {
    final session = await current.read();

    if (session != null) {
      return session;
    }

    final oldSession = await preferences.getString(oldStorageKey);

    if (oldSession == null || oldSession.isEmpty) {
      return null;
    }

    final migratedSession = _migrateOldSession(
      jsonDecode(oldSession) as Map<String, dynamic>,
    );

    await current.write(migratedSession);
    await preferences.remove(oldStorageKey);

    return migratedSession;
  }

  @override
  Future<void> write(String session) async {
    await current.write(session);
    await preferences.remove(oldStorageKey);
  }

  @override
  Future<void> delete() async {
    await current.delete();
    await preferences.remove(oldStorageKey);
  }

  String _migrateOldSession(Map<String, dynamic> oldSession) {
    final email = oldSession['email'] is String
        ? oldSession['email'] as String
        : '';

    return jsonEncode({
      'id': oldSession['uid'],
      'email': email,
      'isGuest': email.isEmpty,
      'accessToken': oldSession['idToken'],
      'refreshToken': oldSession['refreshToken'],
      'expiresAt': oldSession['expiresAt'],
    });
  }
}
