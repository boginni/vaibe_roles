import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:job_radar_core/job_radar_core.dart';

import '../dto/entities/search_strategy_entity.dart';

abstract interface class SearchStrategiesRepository {
  Future<Result<List<SearchStrategyEntity>>> getStrategies(
    SearchJobsParamsEntity params,
  );
}
