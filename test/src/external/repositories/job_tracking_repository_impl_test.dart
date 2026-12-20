import 'package:app_template/src/domain/dto/entities/user_entity.dart';
import 'package:app_template/src/domain/repositories/auth_repository.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:app_template/src/domain/dto/enums/custom_job_status_enum.dart';
import 'package:app_template/src/domain/dto/params/add_custom_job_params_entity.dart';
import 'package:app_template/src/external/datasources/cloud_tracking_datasource.dart';
import 'package:app_template/src/external/repositories/job_tracking_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';
import 'package:job_radar_core/job_radar_core.dart';

class FakeAuth extends Fake implements AuthRepository {
  UserEntity? user;

  @override
  Future<Result<UserEntity>> requireUser() async => switch (user) {
    final UserEntity user => Result.success(user),
    null => Result.failure(SignedOutFailure(StackTrace.current)),
  };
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
  Future<void> save(String uid, TrackedJobRecord record) async {
    if (record.isEmpty) {
      records.remove(record.job.id);
    } else {
      records[record.job.id] = record;
    }
  }
}

void main() {
  late JobTrackingRepositoryImpl repository;
  late FakeAuth auth;
  late FakeCloudTracking cloud;
  const ana = UserEntity(uid: 'ana', email: 'ana@example.com');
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
    now = DateTime.utc(2026, 12, 5, 10);
    auth = FakeAuth()..user = ana;
    cloud = FakeCloudTracking();
    repository = JobTrackingRepositoryImpl(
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
      await repository.setSaved(job, isSaved: true);
      now = now.add(const Duration(days: 1));
      await repository.setApplied(job, isApplied: true);
      await repository.markSeen(job);

      final tracked = (await repository.getTrackedJobs()).success[job.id]!;

      expect(tracked.savedAt?.toUtc(), DateTime.utc(2026, 12, 5, 10));
      expect(tracked.appliedAt?.toUtc(), DateTime.utc(2026, 12, 6, 10));
      expect(tracked.seenAt?.toUtc(), DateTime.utc(2026, 12, 6, 10));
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

      expect(result.success.seenAt?.toUtc(), DateTime.utc(2026, 12, 5, 10));
    },
  );

  test(
    'given a job that is only saved '
    'when unsaved '
    'then removes it from storage',
    () async {
      await repository.setSaved(job, isSaved: true);
      final result = await repository.setSaved(job, isSaved: false);

      expect(result.success.isEmpty, isTrue);
      expect((await repository.getTrackedJobs()).success, isEmpty);
    },
  );

  test(
    'given a saved and applied job '
    'when unsaved '
    'then keeps it as applied',
    () async {
      await repository.setSaved(job, isSaved: true);
      await repository.setApplied(job, isApplied: true);
      await repository.setSaved(job, isSaved: false);

      final tracked = (await repository.getTrackedJobs()).success[job.id]!;

      expect(tracked.isSaved, isFalse);
      expect(tracked.isApplied, isTrue);
    },
  );

  test(
    'given a signed-in user '
    'when they save, see and unsave a job '
    'then the cloud record follows and is removed when empty',
    () async {
      await repository.setSaved(job, isSaved: true);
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

      await repository.setSaved(job, isSaved: false);
      await repository.setSaved(job, isSaved: false);
      expect(cloud.records[job.id]!.savedAt, isNull);

      final seenOnly = (await repository.getTrackedJobs()).success[job.id]!;
      expect(seenOnly.isSeen, isTrue);
    },
  );

  test(
    'given a job found on LinkedIn '
    'when it is added as applied three days ago '
    'then stores it with a manual source and a full link',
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

      final stored = cloud.records[result.success.job.id]!;

      expect(stored.job.source, JobSourceEnum.manual);
      expect(stored.job.title, 'Flutter Developer');
      expect(stored.job.url, 'https://www.linkedin.com/jobs/view/123');
      expect(stored.appliedAt, DateTime(2026, 12, 2));
      expect(stored.savedAt, isNull);
    },
  );

  test(
    'given a signed-in user '
    'when a job is added as saved '
    'then stores it in their cloud collection',
    () async {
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
    },
  );

  test(
    'given a signed-out user '
    'when a job is saved '
    'then fails as signed out and stores nothing',
    () async {
      auth.user = null;

      final result = await repository.setSaved(job, isSaved: true);

      expect(result.failure, isA<SignedOutFailure>());
      expect(cloud.records, isEmpty);
    },
  );

  test(
    'given a job '
    'when marked as not a fit and then restored '
    'then stores the date and removes the record once restored',
    () async {
      final dismissed = await repository.setDismissed(job, isDismissed: true);

      expect(dismissed.success.dismissedAt?.toUtc(), now);
      expect(
        (await repository.getTrackedJobs()).success[job.id]?.isDismissed,
        isTrue,
      );

      await repository.setDismissed(job, isDismissed: false);

      expect((await repository.getTrackedJobs()).success, isEmpty);
    },
  );
}
