import 'dart:io';

import 'package:dio/dio.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';
import 'package:job_radar_core/job_radar_core.dart';
import 'package:job_radar_server/job_radar_server.dart';

Future<void> main(List<String> args) async {
  final env = Platform.environment;

  void log(String message) =>
      stdout.writeln('${DateTime.now().toIso8601String()} $message');

  final projectId = env['FIREBASE_PROJECT_ID'] ?? '';
  final emulatorHost = env['FIRESTORE_EMULATOR_HOST'];
  final serviceAccount = await _serviceAccountJson(env);

  if (projectId.isEmpty || (emulatorHost == null && serviceAccount == null)) {
    stderr.writeln(
      'Set FIREBASE_PROJECT_ID and FIREBASE_SERVICE_ACCOUNT (the key JSON) or '
      'GOOGLE_APPLICATION_CREDENTIALS (its path). See server/README.md.',
    );
    exit(64);
  }

  final token = serviceAccount == null
      ? null
      : ServiceAccountToken(serviceAccount);
  final keywords = (env['JOB_RADAR_KEYWORDS'] ?? '')
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  final collector = Collector(
    store: CloudJobStore(
      FirestoreClient(
        Dio(),
        projectId: projectId,
        emulatorHost: emulatorHost,
        tokenProvider: () async => token == null ? 'owner' : await token(),
      ),
    ),
    service: JobSearchService(
      createDefaultJobSources(
        createJobRadarDio(),
        githubToken: env['GITHUB_TOKEN'] ?? '',
      ),
    ),
    params: keywords.isEmpty
        ? const SearchJobsParamsEntity()
        : SearchJobsParamsEntity(keywords: keywords),
    log: log,
  );

  if (args.contains('--now')) {
    await collector.requestRun();
  }

  final run = await collector.collectIfDue();

  exit(run?.error == null ? 0 : 1);
}

Future<String?> _serviceAccountJson(Map<String, String> env) async {
  final inline = env['FIREBASE_SERVICE_ACCOUNT'] ?? '';

  if (inline.trim().isNotEmpty) {
    return inline;
  }

  final path = env['GOOGLE_APPLICATION_CREDENTIALS'] ?? '';

  return path.isEmpty ? null : File(path).readAsString();
}
