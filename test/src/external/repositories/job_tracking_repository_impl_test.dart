import 'package:app_template/src/domain/dto/enums/custom_job_status_enum.dart';
import 'package:app_template/src/domain/dto/params/add_custom_job_params_entity.dart';
import 'package:app_template/src/external/datasources/job_tracking_datasource.dart';
import 'package:app_template/src/external/datasources/auth_session_datasource.dart';
import 'package:app_template/src/external/datasources/cloud_tracking_datasource.dart';
import 'package:app_template/src/external/repositories/job_tracking_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';
import 'package:job_radar_core/job_radar_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class FakeAuth extends Fake implements AuthSessionDatasource {
  AuthSession? session;

  @override
  Future<AuthSession?> current() async => session;
}

class FakeCloudTracking extends Fake implements CloudTrackingDatasource {
  final records = <String, TrackedJobRecord>{};

  @override
  Future<List<TrackedJobRecord>> getAll(String uid) async =>
      records.values.toList();

  @override
  Future<TrackedJobRecord?> get(String uid, String jobId) async =>
      records[jobId];

  @override
  Future<void> put(String uid, TrackedJobRecord record) async =>
      records[record.job.id] = record;

  @override
  Future<void> remove(String uid, String jobId) async => records.remove(jobId);
}

void main() {
  late JobTrackingRepositoryImpl repository;
  late JobTrackingDatasource local;
  late FakeAuth auth;
  late FakeCloudTracking cloud;
  final session = AuthSession(
    uid: 'ana',
    email: 'ana@example.com',
    idToken: 'token',
    refreshToken: 'refresh',
    expiresAt: DateTime.utc(2100),
  );
  var now = DateTime.utc(2026, 12, 5, 10);

  final job = JobEntity(
    id: 'himalayas:1',
    source: JobSourceEnum.himalayas,
    title: 'Senior Flutter Engineer',
    company: 'Valtech',
    location: 'Portugal',
    url: 'https://example.com/1',
    publishedAt: DateTime.utc(2026, 11, 19),
    description: 'long description that should not be stored',
    isRemote: true,
    salary: 'EUR 4000',
    logoUrl: 'https://example.com/logo.png',
    relevance: JobRelevanceEnum.keywordInTitle,
  );

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    now = DateTime.utc(2026, 12, 5, 10);
    local = JobTrackingDatasource(SharedPreferencesAsync());
    auth = FakeAuth();
    cloud = FakeCloudTracking();
    repository = JobTrackingRepositoryImpl(
      local,
      cloud,
      auth,
      clock: () => now,
    );
  });

  test(
    'given a job '
    'when saved, applied and seen '
    'then persists a snapshot with each date',
    () async {
      await repository.setSaved(job, saved: true);
      now = now.add(const Duration(days: 1));
      await repository.setApplied(job, applied: true);
      await repository.markSeen(job);

      final tracked = (await repository.getTrackedJobs()).success[job.id]!;

      expect(tracked.savedAt, DateTime.utc(2026, 12, 5, 10));
      expect(tracked.appliedAt, DateTime.utc(2026, 12, 6, 10));
      expect(tracked.seenAt, DateTime.utc(2026, 12, 6, 10));
      expect(tracked.job.title, 'Senior Flutter Engineer');
      expect(tracked.job.source, JobSourceEnum.himalayas);
      expect(tracked.job.logoUrl, 'https://example.com/logo.png');
      expect(tracked.job.publishedAt, DateTime.utc(2026, 11, 19));
      expect(tracked.job.description, isEmpty);
    },
  );

  test(
    'given a job already marked as seen '
    'when markSeen is called again '
    'then keeps the first date',
    () async {
      await repository.markSeen(job);
      now = now.add(const Duration(days: 3));
      final result = await repository.markSeen(job);

      expect(result.success.seenAt, DateTime.utc(2026, 12, 5, 10));
    },
  );

  test(
    'given a job that is only saved '
    'when unsaved '
    'then removes it from storage',
    () async {
      await repository.setSaved(job, saved: true);
      final result = await repository.setSaved(job, saved: false);

      expect(result.success.isEmpty, isTrue);
      expect((await repository.getTrackedJobs()).success, isEmpty);
    },
  );

  test(
    'given a saved and applied job '
    'when unsaved '
    'then keeps it as applied',
    () async {
      await repository.setSaved(job, saved: true);
      await repository.setApplied(job, applied: true);
      await repository.setSaved(job, saved: false);

      final tracked = (await repository.getTrackedJobs()).success[job.id]!;

      expect(tracked.isSaved, isFalse);
      expect(tracked.isApplied, isTrue);
    },
  );

  test(
    'given jobs tracked while signed out '
    'when the user signs in '
    'then moves them to their cloud collection, keeping the earliest dates, '
    'and clears local storage',
    () async {
      await repository.setApplied(job, applied: true);
      cloud.records[job.id] = TrackedJobRecord(
        job: job,
        appliedAt: DateTime.utc(2026, 12, 1),
        savedAt: DateTime.utc(2026, 12, 2),
      );
      auth.session = session;

      final tracked = (await repository.getTrackedJobs()).success[job.id]!;

      expect(tracked.appliedAt, DateTime.utc(2026, 12, 1).toLocal());
      expect(tracked.isSaved, isTrue);
      expect(await local.getAll(), isEmpty);
    },
  );

  test(
    'given a signed-in user '
    'when they save, see and unsave a job '
    'then the cloud record follows and is removed when empty',
    () async {
      auth.session = session;

      await repository.setSaved(job, saved: true);
      now = now.add(const Duration(days: 1));
      await repository.markSeen(job);
      await repository.markSeen(job);

      expect(
        cloud.records[job.id]!.savedAt?.toUtc(),
        DateTime.utc(2026, 12, 5, 10),
      );
      expect(
        cloud.records[job.id]!.seenAt?.toUtc(),
        DateTime.utc(2026, 12, 6, 10),
      );
      expect(cloud.records[job.id]!.job.description, isEmpty);
      expect(await local.getAll(), isEmpty);

      await repository.setSaved(job, saved: false);
      await repository.setSaved(job, saved: false);
      expect(cloud.records[job.id]!.savedAt, isNull);

      final seenOnly = (await repository.getTrackedJobs()).success[job.id]!;
      expect(seenOnly.isSeen, isTrue);
    },
  );

  test(
    'given a signed-out user '
    'when a job found on LinkedIn is added as applied three days ago '
    'then stores it locally with a manual source and a full link',
    () async {
      final result = await repository.addCustomJob(
        AddCustomJobParamsEntity(
          title: ' Flutter Developer ',
          company: 'Acme',
          url: 'www.linkedin.com/jobs/view/123',
          status: CustomJobStatusEnum.applied,
          date: DateTime(2026, 12, 2),
        ),
      );

      final stored = (await local.getAll())[result.success.job.id]!;

      expect(stored.job.source, JobSourceEnum.manual);
      expect(stored.job.title, 'Flutter Developer');
      expect(stored.job.url, 'https://www.linkedin.com/jobs/view/123');
      expect(stored.appliedAt, DateTime(2026, 12, 2));
      expect(stored.isSaved, isFalse);
    },
  );

  test(
    'given a signed-in user '
    'when a job is added as saved '
    'then stores it in their cloud collection, not locally',
    () async {
      auth.session = session;

      final result = await repository.addCustomJob(
        AddCustomJobParamsEntity(
          title: 'Mobile Engineer',
          company: 'Acme',
          status: CustomJobStatusEnum.saved,
          date: DateTime(2026, 12, 5),
        ),
      );

      final record = cloud.records[result.success.job.id]!;
      expect(record.savedAt, DateTime(2026, 12, 5));
      expect(record.job.source, JobSourceEnum.manual);
      expect(await local.getAll(), isEmpty);
    },
  );
}
