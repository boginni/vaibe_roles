import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';
import 'package:job_radar_core/job_radar_core.dart';
import 'package:job_collector_service/job_collector_service.dart';

Future<void> main(List<String> args) async {
  final env = {...await _envFile(), ...Platform.environment};

  void log(String message) =>
      stdout.writeln('${DateTime.now().toIso8601String()} $message');

  final projectId = env['FIREBASE_PROJECT_ID'] ?? '';
  final emulatorHost = env['FIRESTORE_EMULATOR_HOST'];
  final serviceAccount = await _serviceAccountJson(env);

  if (projectId.isEmpty || (emulatorHost == null && serviceAccount == null)) {
    stderr.writeln(
      'Set FIREBASE_PROJECT_ID and FIREBASE_SERVICE_ACCOUNT (the key JSON) or '
      'GOOGLE_APPLICATION_CREDENTIALS (its path). See components/job_collector_service/README.md.',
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
    datasource: CloudJobDatasource(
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

  if (args.contains('--pause')) {
    await collector.setPaused(isPaused: true);
  }

  if (args.contains('--resume')) {
    await collector.setPaused(isPaused: false);
  }

  if (args.contains('--now')) {
    await collector.requestRun();
  }

  final run = await collector.collectIfDue();

  if (args.contains('--status-json')) {
    stdout.writeln(
      'STATUS ${jsonEncode(_status(collector, await collector.loadState()))}',
    );
  }

  exit(run?.error == null ? 0 : 1);
}

Map<String, Object?> _status(Collector collector, RadarState state) {
  final lastRun = state.lastRun;

  return {
    'isPaused': state.isPaused,
    'hasPendingRequest': state.hasPendingRequest,
    'nextCheckAt': collector.nextCheckAt(state)?.toUtc().toIso8601String(),
    'lastRun': lastRun == null
        ? null
        : {
            'finishedAt': (lastRun.finishedAt ?? lastRun.startedAt)
                .toUtc()
                .toIso8601String(),
            'foundJobs': lastRun.foundJobs,
            'newJobs': lastRun.newJobs,
            'failedSources': lastRun.failedSources.keys.toList(),
            'error': lastRun.error,
          },
  };
}

Future<String?> _serviceAccountJson(Map<String, String> env) async {
  final inline = env['FIREBASE_SERVICE_ACCOUNT'] ?? '';

  if (inline.trim().isNotEmpty) {
    return inline;
  }

  final path = env['GOOGLE_APPLICATION_CREDENTIALS'] ?? '';

  if (path.isEmpty) {
    return null;
  }

  final file = File(path);

  if (!file.existsSync()) {
    stderr.writeln(
      'Service-account key not found at $path. Download it from Firebase: '
      'Project settings → Service accounts → Generate new private key.',
    );
    exit(66);
  }

  return file.readAsString();
}

Future<Map<String, String>> _envFile() async {
  final candidates = [
    Platform.environment['JOB_RADAR_ENV_FILE'],
    'secrects/collector.env',
    '../../secrects/collector.env',
  ].whereType<String>();

  for (final candidate in candidates) {
    final file = File(candidate);

    if (!file.existsSync()) {
      continue;
    }

    final values = <String, String>{};

    for (final line in await file.readAsLines()) {
      final trimmed = line.trim();
      final separator = trimmed.indexOf('=');

      if (trimmed.startsWith('#') || separator <= 0) {
        continue;
      }

      values[trimmed.substring(0, separator).trim()] = trimmed
          .substring(separator + 1)
          .trim();
    }

    final credentials = values['GOOGLE_APPLICATION_CREDENTIALS'];

    if (credentials != null &&
        credentials.isNotEmpty &&
        !credentials.startsWith('/')) {
      values['GOOGLE_APPLICATION_CREDENTIALS'] =
          '${file.absolute.parent.path}/$credentials';
    }

    return values;
  }

  return const {};
}
