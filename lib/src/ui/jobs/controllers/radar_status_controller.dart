import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';

import '../../../domain/repositories/auth_repository.dart';
import '../../../domain/repositories/radar_repository.dart';
import 'radar_status_store.dart';

class RadarStatusController {
  final RadarRepository radarRepository;
  final AuthRepository authRepository;
  final RadarStatusStore store;

  const RadarStatusController(
    this.radarRepository,
    this.authRepository, {
    required this.store,
  });

  Future<void> load() async {
    final pendingUserResult = authRepository.requireUser();
    final statusResult = await radarRepository.getStatus();
    final userResult = await pendingUserResult;

    for (final result in [userResult, statusResult]) {
      if (result.isFailure) {
        store.state = RadarStatusStoreState.failure(result.failure);
        result.failure.throwError();
      }
    }

    store.state = RadarStatusStoreState.success(
      statusResult.success,
      userResult.success,
    );
  }

  Future<Result<void>> pause() =>
      _applyRadarStatus(radarRepository.setPaused(isPaused: true));

  Future<Result<void>> resume() =>
      _applyRadarStatus(radarRepository.setPaused(isPaused: false));

  Future<Result<void>> checkNow() =>
      _applyRadarStatus(radarRepository.requestCheck());

  Future<Result<void>> _applyRadarStatus(
    Future<Result<RadarStatus>> request,
  ) async {
    final result = await request;
    final currentState = store.state;

    if (result.isFailure) {
      return Result.failure(result.failure);
    }

    if (currentState is RadarStatusStoreSuccessState) {
      store.state = RadarStatusStoreState.success(
        result.success,
        currentState.user,
      );
    }

    return const Result.success();
  }
}
