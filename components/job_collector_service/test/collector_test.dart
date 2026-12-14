import 'dart:math';

import 'package:job_radar_cloud/job_radar_cloud.dart';
import 'package:job_radar_core/job_radar_core.dart';
import 'package:job_collector_service/job_collector_service.dart';
import 'package:test/test.dart';

class FakeSource extends JobSourceDatasource {
  int calls = 0;

  @override
  JobSourceEnum get source => JobSourceEnum.remotive;

  @override
  Future<List<JobEntity>> search(SearchJobsParamsEntity params) async {
    calls++;

    return [
      JobEntity(
        id: 'remotive:1',
        source: source,
        title: 'Flutter Developer',
        company: 'Acme',
        location: '',
        url: 'https://example.com/1',
        publishedAt: DateTime.utc(2026, 12, 1),
        description: '',
      ),
    ];
  }
}

class FakeStore implements CloudJobStore {
  RadarState state = const RadarState();
  final saved = <List<JobEntity>>[];
  Set<JobSourceEnum>? answered;

  @override
  FirestoreClient get firestore => throw UnimplementedError();

  @override
  Future<RadarState> loadState() async => state;

  @override
  Future<void> saveSchedule(RadarState value) async =>
      state = value.copyWith(isPaused: state.isPaused);

  @override
  Future<void> saveLastRun(RadarRun run) async =>
      state = state.copyWith(lastRun: () => run);

  @override
  Future<void> requestRun(DateTime at) async =>
      state = state.copyWith(runRequestedAt: () => at);

  @override
  Future<void> setPaused({required bool paused}) async =>
      state = state.copyWith(isPaused: paused);

  @override
  Future<int> saveResult(
    List<JobEntity> jobs, {
    required Set<JobSourceEnum> answeredSources,
    required DateTime now,
    Set<JobSourceEnum> newestOnlySources = const {},
  }) async {
    saved.add(jobs);
    answered = answeredSources;

    return jobs.length;
  }
}

void main() {
  late FakeStore store;
  late FakeSource source;
  late DateTime now;
  late Collector collector;

  setUp(() {
    store = FakeStore();
    source = FakeSource();
    now = DateTime.utc(2026, 12, 6, 8);
    collector = Collector(
      store: store,
      service: JobSearchService([source]),
      random: Random(1),
      clock: () => now,
    );
  });

  test(
    'given hourly ticks over a day '
    'when the collector runs on each tick '
    'then searches at startup, every 12 hours and once at random, '
    'never twice within an hour',
    () async {
      final runs = <DateTime>[];

      for (var hour = 0; hour < 24; hour++) {
        now = DateTime.utc(2026, 12, 6, 8).add(Duration(hours: hour));

        if (await collector.collectIfDue() != null) {
          runs.add(now);
        }
      }

      expect(runs.first, DateTime.utc(2026, 12, 6, 8));
      expect(runs, contains(DateTime.utc(2026, 12, 6, 20)));
      expect(runs, hasLength(4));

      for (var i = 1; i < runs.length; i++) {
        expect(
          runs[i].difference(runs[i - 1]),
          greaterThanOrEqualTo(const Duration(hours: 1)),
        );
      }

      expect(store.answered, {JobSourceEnum.remotive});
      expect(store.state.lastRun?.foundJobs, 1);
    },
  );

  test(
    'given the radar is paused '
    'when ticks come and then the owner requests a check '
    'then only the requested check runs',
    () async {
      await collector.collectIfDue();
      store.state = store.state.copyWith(isPaused: true);

      now = now.add(const Duration(hours: 13));
      expect(await collector.collectIfDue(), isNull);

      await collector.requestRun();
      final run = await collector.collectIfDue();

      expect(run?.trigger, RunTriggerEnum.manual);
      expect(store.state.hasPendingRequest, isFalse);
      expect(source.calls, 2);
    },
  );

  test(
    'given a first run '
    'when the radar is paused, a check is requested and it is resumed '
    'then the next check follows: none, the earliest allowed time, the schedule',
    () async {
      final firstRunAt = now;
      await collector.collectIfDue();
      final scheduled = collector.nextCheckAt(store.state);

      await collector.setPaused(paused: true);
      expect(collector.nextCheckAt(store.state), isNull);

      now = now.add(const Duration(minutes: 10));
      await collector.requestRun();
      expect(
        collector.nextCheckAt(store.state),
        firstRunAt.add(const Duration(hours: 1)),
      );

      store.state = store.state.copyWith(runRequestedAt: () => null);
      await collector.setPaused(paused: false);
      expect(collector.nextCheckAt(store.state), scheduled);
      expect(scheduled, isNotNull);
    },
  );
}
