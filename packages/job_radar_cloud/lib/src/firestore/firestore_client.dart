import 'package:dio/dio.dart';

import '../cloud_failures.dart';
import 'firestore_value.dart';

class FirestoreDocument {
  const FirestoreDocument({required this.id, required this.data});

  final String id;
  final Map<String, Object?> data;
}

class FirestoreWrite {
  const FirestoreWrite.update(this.path, this.data, {this.mask})
    : isDelete = false;

  const FirestoreWrite.delete(this.path)
    : data = const {},
      mask = null,
      isDelete = true;

  final String path;
  final Map<String, Object?> data;
  final List<String>? mask;
  final bool isDelete;
}

class FirestoreClient {
  FirestoreClient(
    this._dio, {
    required this.projectId,
    required this.tokenProvider,
    this.emulatorHost,
  });

  static const maxWritesPerCommit = 500;

  final Dio _dio;
  final String projectId;
  final Future<String?> Function() tokenProvider;
  final String? emulatorHost;

  String get _root => emulatorHost == null || emulatorHost!.isEmpty
      ? 'https://firestore.googleapis.com/v1'
      : 'http://$emulatorHost/v1';

  String get _database => 'projects/$projectId/databases/(default)';

  String get _documents => '$_root/$_database/documents';

  String _name(String path) => '$_database/documents/$path';

  Future<FirestoreDocument?> get(String path) async {
    final data = await _send('GET', '$_documents/$path', allowNotFound: true);

    return data == null ? null : _document(data as Map<String, dynamic>);
  }

  Future<List<FirestoreDocument>> list(String collectionPath) async {
    final documents = <FirestoreDocument>[];
    String? pageToken;

    do {
      final data = await _send(
        'GET',
        '$_documents/$collectionPath',
        query: {'pageSize': 300, 'pageToken': ?pageToken},
      );
      final page = data is Map<String, dynamic> ? data : const {};
      final items = page['documents'] as List? ?? const [];

      documents.addAll(items.cast<Map<String, dynamic>>().map(_document));
      pageToken = page['nextPageToken'] as String?;
    } while (pageToken != null && pageToken.isNotEmpty);

    return documents;
  }

  Future<List<FirestoreDocument>> whereEqual(
    String collectionId,
    String field,
    Object value,
  ) async {
    final data = await _send(
      'POST',
      '$_documents:runQuery',
      body: {
        'structuredQuery': {
          'from': [
            {'collectionId': collectionId},
          ],
          'where': {
            'fieldFilter': {
              'field': {'fieldPath': field},
              'op': 'EQUAL',
              'value': FirestoreValue.encode(value),
            },
          },
        },
      },
    );
    final rows = data is List ? data : const [];

    return [
      for (final row in rows.cast<Map<String, dynamic>>())
        if (row['document'] case final Map<String, dynamic> document)
          _document(document),
    ];
  }

  Future<void> set(
    String path,
    Map<String, Object?> data, {
    List<String>? mask,
  }) {
    return commit([FirestoreWrite.update(path, data, mask: mask)]);
  }

  Future<void> delete(String path) {
    return commit([FirestoreWrite.delete(path)]);
  }

  Future<void> commit(List<FirestoreWrite> writes) async {
    for (var i = 0; i < writes.length; i += maxWritesPerCommit) {
      final chunk = writes.skip(i).take(maxWritesPerCommit);

      await _send(
        'POST',
        '$_documents:commit',
        body: {
          'writes': [
            for (final write in chunk)
              if (write.isDelete)
                {'delete': _name(write.path)}
              else
                {
                  'update': {
                    'name': _name(write.path),
                    'fields': FirestoreValue.encodeFields(write.data),
                  },
                  if (write.mask case final mask?)
                    'updateMask': {'fieldPaths': mask},
                },
          ],
        },
      );
    }
  }

  FirestoreDocument _document(Map<String, dynamic> json) {
    final name = json['name'] as String;

    return FirestoreDocument(
      id: name.substring(name.lastIndexOf('/') + 1),
      data: FirestoreValue.decodeFields(
        json['fields'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }

  Future<Object?> _send(
    String method,
    String url, {
    Map<String, dynamic>? query,
    Object? body,
    bool allowNotFound = false,
  }) async {
    final token = await tokenProvider();
    final Response<dynamic> response;

    try {
      response = await _dio.request<dynamic>(
        url,
        queryParameters: query,
        data: body,
        options: Options(
          method: method,
          validateStatus: (_) => true,
          headers: {'Authorization': ?(token == null ? null : 'Bearer $token')},
        ),
      );
    } on DioException catch (e, s) {
      throw CloudUnavailableFailure(e.message ?? e.type.name, s);
    }

    final status = response.statusCode ?? 0;

    if (status == 404 && allowNotFound) {
      return null;
    }

    if (status >= 200 && status < 300) {
      return response.data;
    }

    final raw = response.data;
    final data = raw is List && raw.isNotEmpty ? raw.first : raw;
    final error = data is Map ? data['error'] : null;
    final message = error is Map ? '${error['message']}' : '$data';

    throw FirestoreFailure(status, message, StackTrace.current);
  }
}
