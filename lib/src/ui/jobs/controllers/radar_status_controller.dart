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
    if (!authRepository.isAvailable) {
      store.state = RadarStatusStoreState.hidden();
      return;
    }

    final (userResult, statusResult) = await (
      authRepository.currentUser(),
      radarRepository.getStatus(),
    ).wait;

    for (final result in [userResult, statusResult]) {
      if (result.isFailure) {
        store.state = RadarStatusStoreState.failure(result.failure);
        result.failure.throwError();
      }
    }

    final user = userResult.success;
    final status = statusResult.success;

    store.state = user == null || status == null
        ? RadarStatusStoreState.signedOut()
        : RadarStatusStoreState.success(status, user);
  }

  Future<Result<void>> pause() =>
      _apply(radarRepository.setPaused(paused: true));

  Future<Result<void>> resume() =>
      _apply(radarRepository.setPaused(paused: false));

  Future<Result<void>> checkNow() => _apply(radarRepository.requestCheck());

  Future<Result<void>> signOut() async {
    final result = await authRepository.signOut();

    if (result.isSuccess) {
      store.state = RadarStatusStoreState.signedOut();
    }

    return result;
  }

  Future<Result<void>> _apply(Future<Result<RadarStatus>> request) async {
    final result = await request;
    final current = store.state;

    if (result.isFailure) {
      return Result.failure(result.failure);
    }

    if (current is RadarStatusStoreSuccessState) {
      store.state = RadarStatusStoreState.success(result.success, current.user);
    }

    return const Result.success();
  }
}
