import '../entities/job_entity.dart';
import '../enums/job_source_enum.dart';
import '../params/search_jobs_params_entity.dart';

abstract class JobSourceDatasource {
  const JobSourceDatasource();

  JobSourceEnum get source;

  bool get listsOnlyNewest => false;

  Future<List<JobEntity>> search(SearchJobsParamsEntity params);
}
