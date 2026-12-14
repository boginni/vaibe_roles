import 'dart:convert';

import 'package:feature_auth/feature_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Sessions saved before feature_auth: without this, guests would be signed
// out for good and lose their saved jobs.
class MigratingAuthSessionDatasource implements AuthSessionDatasource {
  const MigratingAuthSessionDatasource(this.preferences, this.current);

  static const oldStorageKey = 'auth_session_v1';

  final SharedPreferencesAsync preferences;
  final AuthSessionDatasource current;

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

    final migrated = _migrate(jsonDecode(oldSession) as Map<String, dynamic>);
    await current.write(migrated);
    await preferences.remove(oldStorageKey);

    return migrated;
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

  String _migrate(Map<String, dynamic> old) {
    final email = old['email'] is String ? old['email'] as String : '';

    return jsonEncode({
      'id': old['uid'],
      'email': email,
      'isGuest': email.isEmpty,
      'accessToken': old['idToken'],
      'refreshToken': old['refreshToken'],
      'expiresAt': old['expiresAt'],
    });
  }
}
