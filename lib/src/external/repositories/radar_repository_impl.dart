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
    try {
      return Result.success(await _status(await _uid()));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<RadarStatus>> setPaused({required bool paused}) async {
    try {
      final uid = await _uid();
      await cloud.setPaused(paused: paused);

      return Result.success(await _status(uid));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<RadarStatus>> requestCheck() async {
    try {
      final uid = await _uid();
      final state = await cloud.getRadarState();

      if (!schedule.canRunManually(state, clock())) {
        throw RadarCheckTooSoonFailure(
          schedule.nextAllowedRunAt(state),
          StackTrace.current,
        );
      }

      await cloud.requestRun(clock());

      return Result.success(await _status(uid));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Future<String> _uid() async {
    final result = await auth.requireUser();

    if (result.isFailure) {
      result.failure.throwError();
    }

    return result.success.uid;
  }

  Future<RadarStatus> _status(String uid) async {
    final (state, isOwner) = await (
      cloud.getRadarState(),
      cloud.isOwner(uid),
    ).wait;

    return RadarStatus.fromState(state, isOwner: isOwner, schedule: schedule);
  }
}
