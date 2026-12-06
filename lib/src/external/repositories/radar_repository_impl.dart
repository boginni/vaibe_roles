import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';

import '../../domain/errors/radar_check_too_soon_failure.dart';
import '../../domain/repositories/radar_repository.dart';
import '../datasources/auth_session_datasource.dart';
import '../datasources/cloud_jobs_datasource.dart';

class RadarRepositoryImpl implements RadarRepository {
  final AuthSessionDatasource auth;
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
  Future<Result<RadarStatus?>> getStatus() async {
    try {
      final session = await auth.current();

      if (session == null) {
        return const Result.success(null);
      }

      return Result.success(await _status(session));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<RadarStatus>> setPaused({required bool paused}) async {
    try {
      final session = await _session();
      await cloud.setPaused(paused: paused);

      return Result.success(await _status(session));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<RadarStatus>> requestCheck() async {
    try {
      final session = await _session();
      final state = await cloud.getRadarState();

      if (!schedule.canRunManually(state, clock())) {
        throw RadarCheckTooSoonFailure(
          schedule.nextAllowedRunAt(state),
          StackTrace.current,
        );
      }

      await cloud.requestRun(clock());

      return Result.success(await _status(session));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Future<AuthSession> _session() async {
    final session = await auth.current();

    if (session == null) {
      throw SignedOutFailure(StackTrace.current);
    }

    return session;
  }

  Future<RadarStatus> _status(AuthSession session) async {
    final (state, isOwner) = await (
      cloud.getRadarState(),
      cloud.isOwner(session.uid),
    ).wait;

    return RadarStatus.fromState(state, isOwner: isOwner, schedule: schedule);
  }
}
