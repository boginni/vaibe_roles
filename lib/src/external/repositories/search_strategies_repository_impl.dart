import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:job_radar_core/job_radar_core.dart';

import '../../domain/dto/entities/search_strategy_entity.dart';
import '../../domain/repositories/search_strategies_repository.dart';
import '../datasources/search_strategies_datasource.dart';

class SearchStrategiesRepositoryImpl implements SearchStrategiesRepository {
  final SearchStrategiesDatasource datasource;

  const SearchStrategiesRepositoryImpl(this.datasource);

  @override
  Future<Result<List<SearchStrategyEntity>>> getStrategies(
    SearchJobsParamsEntity params,
  ) async {
    try {
      return Result.success(
        await datasource.getStrategies(params.primaryKeyword),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
