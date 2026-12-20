import 'dart:convert';

import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;

class ServiceAccountToken {
  ServiceAccountToken(this._serviceAccountJson);

  static const scopes = ['https://www.googleapis.com/auth/datastore'];

  final String _serviceAccountJson;
  AccessCredentials? _credentials;

  Future<String> call() async {
    final cachedCredentials = _credentials;
    final hasExpired = cachedCredentials?.accessToken.hasExpired ?? true;

    if (cachedCredentials != null && hasExpired == false) {
      return cachedCredentials.accessToken.data;
    }

    final client = http.Client();

    try {
      final credentials = await obtainAccessCredentialsViaServiceAccount(
        ServiceAccountCredentials.fromJson(jsonDecode(_serviceAccountJson)),
        scopes,
        client,
      );

      _credentials = credentials;

      return credentials.accessToken.data;
    } finally {
      client.close();
    }
  }
}
