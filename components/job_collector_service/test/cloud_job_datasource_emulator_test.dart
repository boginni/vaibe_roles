@Tags(['emulator'])
library;

import 'package:dio/dio.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';
import 'package:job_radar_core/job_radar_core.dart';
import 'package:job_collector_service/job_collector_service.dart';
import 'package:test/test.dart';

const projectId = 'demo-job-radar';
const host = 'localhost:8080';

JobEntity job(String id, {JobSourceEnum source = JobSourceEnum.remotive}) {
  return JobEntity(
    id: id,
    source: source,
    title: 'Flutter Developer $id',
    company: 'Acme',
    location: '',
    url: 'https://example.com/$id',
    publishedAt: DateTime.utc(2026, 12, 1),
    description: '',
    relevance: JobRelevanceEnum.keywordInTitle,
  );
}

void main() {
  final firestore = FirestoreClient(
    Dio(),
    projectId: projectId,
    emulatorHost: host,
    tokenProvider: () async => 'owner',
  );
  final datasource = CloudJobDatasource(firestore);

  setUp(() async {
    await Dio().delete<void>(
      'http://$host/emulator/v1/projects/$projectId/databases/(default)/documents',
    );
  });

  test(
    'given two collector runs '
    'when results are saved to Firestore '
    'then counts new jobs, keeps first-seen dates and deactivates jobs '
    'that left a source that answered',
    () async {
      final day1 = DateTime.utc(2026, 12, 1);
      final day2 = DateTime.utc(2026, 12, 2);

      expect(
        await datasource.saveResult(
          [
            job('remotive:a'),
            job('remotive:b'),
            job('himalayas:h', source: JobSourceEnum.himalayas),
          ],
          answeredSources: {JobSourceEnum.remotive, JobSourceEnum.himalayas},
          now: day1,
        ),
        3,
      );
      expect(
        await datasource.saveResult(
          [job('remotive:a'), job('remotive:c')],
          answeredSources: {JobSourceEnum.remotive},
          now: day2,
        ),
        1,
      );

      final all = {
        for (final document in await firestore.list(CloudPaths.jobs))
          RadarJob.fromFields(document.data).job.id: RadarJob.fromFields(
            document.data,
          ),
      };

      expect(all['remotive:a']!.firstSeenAt, day1);
      expect(all['remotive:a']!.lastSeenAt, day2);
      expect(all['remotive:b']!.isActive, isFalse);
      expect(all['himalayas:h']!.isActive, isTrue);
      expect(all['remotive:c']!.isActive, isTrue);
    },
  );

  test(
    'given a source that lists only its newest jobs '
    'when a job falls out of that list '
    'then it stays open until it is too old',
    () async {
      const source = JobSourceEnum.jobdata;
      final day1 = DateTime.utc(2026, 12, 1);

      Future<bool> isActiveOn(DateTime now) async {
        await datasource.saveResult(
          [],
          answeredSources: {source},
          newestOnlySources: {source},
          now: now,
        );
        final document = await firestore.get(CloudPaths.job('jobdata:a'));

        return RadarJob.fromFields(document!.data).isActive;
      }

      await datasource.saveResult(
        [job('jobdata:a', source: source)],
        answeredSources: {source},
        newestOnlySources: {source},
        now: day1,
      );

      expect(await isActiveOn(day1.add(const Duration(days: 20))), isTrue);
      expect(await isActiveOn(day1.add(const Duration(days: 31))), isFalse);
    },
  );

  test(
    'given the owner paused the radar '
    'when the collector saves its schedule and last run '
    'then the pause stays as the owner left it',
    () async {
      await firestore.set(CloudPaths.radarState, {'isPaused': true});

      await datasource.saveSchedule(
        RadarState(lastRunAt: DateTime.utc(2026, 12, 6)),
      );
      await datasource.saveLastRun(
        RadarRun(
          trigger: RunTriggerEnum.manual,
          startedAt: DateTime.utc(2026, 12, 6),
        ),
      );

      final state = await datasource.loadState();
      expect(state.isPaused, isTrue);
      expect(state.lastRunAt, DateTime.utc(2026, 12, 6));
      expect(state.lastRun?.trigger, RunTriggerEnum.manual);
    },
  );
}
