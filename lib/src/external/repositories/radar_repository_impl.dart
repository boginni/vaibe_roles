import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';

import '../../domain/errors/radar_check_too_soon_failure.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/radar_repository.dart';
import '../datasources/cloud_jobs_datasource.dart';

class RadarRepositoryImpl implements RadarRepository {
  final AuthRepository auth;
  final CloudJobsDatasource cloud;
  final RunSchedule schedule;
  final DateTime Function() clock;

  RadarRepositoryImpl(
    this.auth,
    this.cloud, {
    this.schedule = const RunSchedule(),
    DateTime Function()? clock,
  }) : clock = clock ?? (() => DateTime.now().toUtc());

  @override
  Future<Result<RadarStatus>> getStatus() async {
    final userResult = await auth.requireUser();

    if (userResult.isFailure) {
      return Result.failure(userResult.failure);
    }

    try {
      final uid = userResult.success.uid;
      final isOwner = await cloud.isOwner(uid);
      final state = await cloud.getRadarState();

      return Result.success(
        RadarStatus.fromState(state, isOwner: isOwner, schedule: schedule),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<RadarStatus>> setPaused({required bool isPaused}) async {
    final userResult = await auth.requireUser();

    if (userResult.isFailure) {
      return Result.failure(userResult.failure);
    }

    try {
      final uid = userResult.success.uid;

      await cloud.setPaused(isPaused: isPaused);

      final isOwner = await cloud.isOwner(uid);
      final state = await cloud.getRadarState();

      return Result.success(
        RadarStatus.fromState(state, isOwner: isOwner, schedule: schedule),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<RadarStatus>> requestCheck() async {
    final userResult = await auth.requireUser();

    if (userResult.isFailure) {
      return Result.failure(userResult.failure);
    }

    try {
      final uid = userResult.success.uid;
      final currentState = await cloud.getRadarState();
      final canRun = schedule.canRunManually(currentState, clock());

      if (canRun == false) {
        throw RadarCheckTooSoonFailure(
          schedule.nextAllowedRunAt(currentState),
          StackTrace.current,
        );
      }

      await cloud.requestRun(clock());

      final isOwner = await cloud.isOwner(uid);
      final state = await cloud.getRadarState();

      return Result.success(
        RadarStatus.fromState(state, isOwner: isOwner, schedule: schedule),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
