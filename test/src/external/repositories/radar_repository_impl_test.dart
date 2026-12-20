import 'package:app_template/src/domain/dto/entities/user_entity.dart';
import 'package:app_template/src/domain/repositories/auth_repository.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:app_template/src/domain/errors/radar_check_too_soon_failure.dart';
import 'package:app_template/src/external/datasources/cloud_jobs_datasource.dart';
import 'package:app_template/src/external/repositories/radar_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';

class FakeAuth extends Fake implements AuthRepository {
  UserEntity? user;

  @override
  Future<Result<UserEntity>> requireUser() async => switch (user) {
    final UserEntity user => Result.success(user),
    null => Result.failure(SignedOutFailure(StackTrace.current)),
  };
}

class FakeCloudJobs extends Fake implements CloudJobsDatasource {
  RadarState state = const RadarState();
  bool owner = false;

  @override
  Future<RadarState> getRadarState() async => state;

  @override
  Future<bool> isOwner(String uid) async => owner;

  @override
  Future<void> requestRun(DateTime requestedAt) async =>
      state = state.copyWith(runRequestedAt: () => requestedAt);

  @override
  Future<void> setPaused({required bool isPaused}) async =>
      state = state.copyWith(isPaused: isPaused);
}

void main() {
  late FakeAuth auth;
  late FakeCloudJobs cloud;
  late RadarRepositoryImpl repository;
  final now = DateTime.utc(2026, 12, 6, 12);

  setUp(() {
    auth = FakeAuth()
      ..user = const UserEntity(uid: 'owner', email: 'owner@example.com');
    cloud = FakeCloudJobs()..owner = true;
    repository = RadarRepositoryImpl(auth, cloud, clock: () => now);
  });

  test(
    'given a signed-out user '
    'when the status is asked '
    'then fails as signed out',
    () async {
      auth.user = null;

      expect((await repository.getStatus()).failure, isA<SignedOutFailure>());
    },
  );

  test(
    'given the last check 30 minutes ago '
    'when the owner asks for a check '
    'then fails with the next allowed time and requests nothing',
    () async {
      cloud.state = RadarState(
        lastRunAt: now.subtract(const Duration(minutes: 30)),
      );

      final result = await repository.requestCheck();

      expect(
        result.failure,
        isA<RadarCheckTooSoonFailure>().having(
          (e) => e.nextAllowedAt,
          'next allowed',
          now.add(const Duration(minutes: 30)),
        ),
      );
      expect(cloud.state.runRequestedAt, isNull);
    },
  );

  test(
    'given the last check two hours ago '
    'when the owner asks for a check and pauses '
    'then the status shows the pending request and the pause',
    () async {
      cloud.state = RadarState(
        lastRunAt: now.subtract(const Duration(hours: 2)),
        cycleStartAt: now.subtract(const Duration(hours: 2)),
      );

      final requested = await repository.requestCheck();
      final paused = await repository.setPaused(isPaused: true);

      expect(requested.success.hasPendingRequest, isTrue);
      expect(paused.success.isPaused, isTrue);
      expect(paused.success.isOwner, isTrue);
      expect(paused.success.nextRunAt, isNull);
    },
  );
}
