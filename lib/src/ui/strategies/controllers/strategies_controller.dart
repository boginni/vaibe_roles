import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:job_radar_core/job_radar_core.dart';

import '../../../domain/dto/entities/search_strategy_entity.dart';
import '../../../domain/repositories/device_runtime_repository.dart';
import '../../../domain/repositories/search_strategies_repository.dart';
import 'strategies_store.dart';

class StrategiesController {
  final SearchStrategiesRepository strategiesRepository;
  final DeviceRuntimeRepository runtimeRepository;
  final StrategiesStore store;

  const StrategiesController(
    this.strategiesRepository,
    this.runtimeRepository, {
    required this.store,
  });

  Future<void> load() async {
    store.state = StrategiesStoreState.loading();

    const params = SearchJobsParamsEntity();
    final result = await strategiesRepository.getStrategies(params);

    if (result.isFailure) {
      store.state = StrategiesStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = StrategiesStoreState.success(
      result.success,
      keyword: params.primaryKeyword,
    );
  }

  Future<Result<void>> openStrategy(SearchStrategyEntity strategy) {
    return runtimeRepository.openUrl(strategy.url);
  }
}
