import 'package:job_radar_cloud/job_radar_cloud.dart';
import 'package:job_radar_core/job_radar_core.dart';
import 'package:test/test.dart';

void main() {
  final job = JobEntity(
    id: 'companyBoards:greenhouse/nubank:123',
    source: JobSourceEnum.companyBoards,
    title: 'Senior Flutter Engineer',
    company: 'Nubank',
    location: 'São Paulo',
    url: 'https://boards.greenhouse.io/nubank/jobs/123',
    publishedAt: DateTime.utc(2026, 12, 1, 10),
    description: 'x' * 7000,
    tags: const ['flutter', 'dart'],
    isRemote: false,
    relevance: JobRelevanceEnum.keywordInTitle,
  );

  test(
    'given every kind of value '
    'when encoded and decoded as Firestore values '
    'then comes back the same',
    () {
      final fields = <String, Object?>{
        'text': 'olá',
        'number': 42,
        'ratio': 0.5,
        'flag': true,
        'nothing': null,
        'when': DateTime.utc(2026, 12, 6, 1, 2, 3),
        'list': ['a', 1],
        'map': {'nested': false},
      };

      final encoded = FirestoreValue.encodeFields(fields);
      expect(encoded['number'], {'integerValue': '42'});
      expect(FirestoreValue.decodeFields(encoded), fields);
    },
  );

  test(
    'given a job id with slashes and colons '
    'when turned into a document id '
    'then it is a single safe segment, different per job',
    () {
      final id = CloudPaths.documentId(job.id);

      expect(id, matches(RegExp(r'^j[A-Za-z0-9_-]+$')));
      expect(CloudPaths.documentId('${job.id}4'), isNot(id));
      expect(CloudPaths.job(job.id), 'jobs/$id');
    },
  );

  test(
    'given a radar job '
    'when stored and read back '
    'then keeps every field and trims long descriptions',
    () {
      final stored = RadarJob(
        job: job,
        firstSeenAt: DateTime.utc(2026, 12, 2),
        lastSeenAt: DateTime.utc(2026, 12, 5),
        isActive: true,
      ).toFields();
      final read = RadarJob.fromFields(
        FirestoreValue.decodeFields(FirestoreValue.encodeFields(stored)),
      );

      expect(read.job.id, job.id);
      expect(read.job.source, JobSourceEnum.companyBoards);
      expect(read.job.publishedAt, job.publishedAt);
      expect(read.job.tags, ['flutter', 'dart']);
      expect(read.job.relevance, JobRelevanceEnum.keywordInTitle);
      expect(read.job.description, hasLength(JobFields.maxDescriptionLength));
      expect(read.firstSeenAt, DateTime.utc(2026, 12, 2));
      expect(read.isActive, isTrue);
    },
  );

  test(
    'given a tracked manual job and a radar state '
    'when stored and read back '
    'then keeps dates and drops the description',
    () {
      final record = TrackedJobRecord(
        job: JobEntity(
          id: 'manual:1',
          source: JobSourceEnum.manual,
          title: job.title,
          company: job.company,
          location: '',
          url: '',
          publishedAt: null,
          description: 'not stored',
        ),
        appliedAt: DateTime.utc(2026, 12, 3),
        dismissedAt: DateTime.utc(2026, 12, 4),
      );
      final read = TrackedJobRecord.fromFields(
        FirestoreValue.decodeFields(
          FirestoreValue.encodeFields(record.toFields()),
        ),
      );

      expect(read.job.source, JobSourceEnum.manual);
      expect(read.job.description, isEmpty);
      expect(read.appliedAt, DateTime.utc(2026, 12, 3));
      expect(read.savedAt, isNull);
      expect(read.dismissedAt, DateTime.utc(2026, 12, 4));

      final state = RadarState(
        isPaused: true,
        lastRunAt: DateTime.utc(2026, 12, 5),
        lastRun: RadarRun(
          trigger: RunTriggerEnum.random,
          startedAt: DateTime.utc(2026, 12, 5),
          failedSources: const {'remoteOk': 'timeout'},
        ),
      );
      final readState = RadarState.fromFields(
        FirestoreValue.decodeFields(
          FirestoreValue.encodeFields(state.toFields()),
        ),
      );

      expect(readState.isPaused, isTrue);
      expect(readState.lastRun?.trigger, RunTriggerEnum.random);
      expect(readState.lastRun?.failedSources, {'remoteOk': 'timeout'});
    },
  );
}
