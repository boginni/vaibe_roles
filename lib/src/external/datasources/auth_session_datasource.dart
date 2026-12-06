import 'dart:convert';

import 'package:job_radar_cloud/job_radar_cloud.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthSessionDatasource {
  AuthSessionDatasource(
    this.client,
    this.preferences, {
    DateTime Function()? clock,
  }) : _clock = clock ?? (() => DateTime.now().toUtc());

  static const storageKey = 'auth_session_v1';

  final FirebaseAuthClient? client;
  final SharedPreferencesAsync preferences;
  final DateTime Function() _clock;

  Future<AuthSession?>? _refreshing;

  bool get isAvailable => client != null;

  Future<AuthSession?> current() async {
    if (client == null) {
      return null;
    }

    final raw = await preferences.getString(storageKey);

    if (raw == null || raw.isEmpty) {
      return null;
    }

    final session = AuthSession.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );

    if (!session.isExpiredAt(_clock())) {
      return session;
    }

    return _refreshing ??= _refresh(session).whenComplete(
      () => _refreshing = null,
    );
  }

  Future<String?> idToken() async => (await current())?.idToken;

  Future<AuthSession> signIn(String email, String password) async {
    return _save(await _client.signIn(email, password));
  }

  Future<AuthSession> signUp(String email, String password) async {
    return _save(await _client.signUp(email, password));
  }

  Future<void> sendPasswordReset(String email) {
    return _client.sendPasswordReset(email);
  }

  Future<void> signOut() => preferences.remove(storageKey);

  FirebaseAuthClient get _client {
    final value = client;

    if (value == null) {
      throw SignedOutFailure(StackTrace.current);
    }

    return value;
  }

  Future<AuthSession?> _refresh(AuthSession session) async {
    try {
      return await _save(await _client.refresh(session));
    } on FirebaseAuthFailure catch (e) {
      if (!e.isSessionExpired) {
        rethrow;
      }

      await signOut();

      return null;
    }
  }

  Future<AuthSession> _save(AuthSession session) async {
    await preferences.setString(storageKey, jsonEncode(session.toJson()));

    return session;
  }
}
