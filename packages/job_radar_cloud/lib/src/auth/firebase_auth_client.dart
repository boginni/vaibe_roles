import 'package:dio/dio.dart';

import '../cloud_failures.dart';
import 'auth_session.dart';

class FirebaseAuthClient {
  FirebaseAuthClient(
    this._dio, {
    required this.apiKey,
    String? emulatorHost,
  }) : _identityRoot = emulatorHost == null || emulatorHost.isEmpty
           ? 'https://identitytoolkit.googleapis.com/v1'
           : 'http://$emulatorHost/identitytoolkit.googleapis.com/v1',
       _tokenRoot = emulatorHost == null || emulatorHost.isEmpty
           ? 'https://securetoken.googleapis.com/v1'
           : 'http://$emulatorHost/securetoken.googleapis.com/v1';

  final Dio _dio;
  final String apiKey;
  final String _identityRoot;
  final String _tokenRoot;

  Future<AuthSession> signUp(String email, String password) {
    return _passwordRequest('accounts:signUp', email, password);
  }

  Future<AuthSession> signIn(String email, String password) {
    return _passwordRequest('accounts:signInWithPassword', email, password);
  }

  Future<AuthSession> signInAnonymously() async {
    final data = await _post('$_identityRoot/accounts:signUp', {
      'returnSecureToken': true,
    });

    return _session(data);
  }

  Future<AuthSession> linkEmailPassword(
    AuthSession session,
    String email,
    String password,
  ) async {
    final data = await _post('$_identityRoot/accounts:signUp', {
      'idToken': session.idToken,
      'email': email.trim(),
      'password': password,
      'returnSecureToken': true,
    });

    return _session(data);
  }

  Future<void> sendPasswordReset(String email) async {
    await _post('$_identityRoot/accounts:sendOobCode', {
      'requestType': 'PASSWORD_RESET',
      'email': email.trim(),
    });
  }

  Future<AuthSession> refresh(AuthSession session) async {
    final data = await _post(
      '$_tokenRoot/token',
      {'grant_type': 'refresh_token', 'refresh_token': session.refreshToken},
      form: true,
    );

    return AuthSession(
      uid: '${data['user_id']}',
      email: session.email,
      idToken: '${data['id_token']}',
      refreshToken: '${data['refresh_token']}',
      expiresAt: _expiry(data['expires_in']),
    );
  }

  Future<AuthSession> _passwordRequest(
    String endpoint,
    String email,
    String password,
  ) async {
    final data = await _post('$_identityRoot/$endpoint', {
      'email': email.trim(),
      'password': password,
      'returnSecureToken': true,
    });

    return _session(data);
  }

  AuthSession _session(Map<String, dynamic> data) {
    return AuthSession(
      uid: '${data['localId']}',
      email: data['email'] is String ? data['email'] as String : '',
      idToken: '${data['idToken']}',
      refreshToken: '${data['refreshToken']}',
      expiresAt: _expiry(data['expiresIn']),
    );
  }

  DateTime _expiry(Object? seconds) {
    final value = int.tryParse('$seconds') ?? 3600;

    return DateTime.now().toUtc().add(Duration(seconds: value));
  }

  Future<Map<String, dynamic>> _post(
    String url,
    Map<String, Object?> body, {
    bool form = false,
  }) async {
    final Response<dynamic> response;

    try {
      response = await _dio.post<dynamic>(
        url,
        queryParameters: {'key': apiKey},
        data: body,
        options: Options(
          validateStatus: (_) => true,
          contentType: form
              ? Headers.formUrlEncodedContentType
              : Headers.jsonContentType,
        ),
      );
    } on DioException catch (e, s) {
      throw CloudUnavailableFailure(e.message ?? e.type.name, s);
    }

    final data = response.data;
    final status = response.statusCode ?? 0;

    if (status >= 200 && status < 300 && data is Map<String, dynamic>) {
      return data;
    }

    final error = data is Map ? data['error'] : null;
    final message = error is Map ? '${error['message']}' : 'HTTP $status';

    throw FirebaseAuthFailure(
      message.split(RegExp(r'[\s:]')).first,
      StackTrace.current,
    );
  }
}
