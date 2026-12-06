import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../enums/job_source_enum.dart';
import 'job_entity.dart';

class JobSearchResultEntity {
  final List<JobEntity> jobs;
  final Map<JobSourceEnum, int> jobCountBySource;
  final Map<JobSourceEnum, Failure> failedSources;

  const JobSearchResultEntity({
    required this.jobs,
    required this.jobCountBySource,
    required this.failedSources,
  });
}
