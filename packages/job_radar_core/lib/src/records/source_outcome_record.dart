import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/job_entity.dart';
import '../dto/enums/job_source_enum.dart';

class SourceOutcomeRecord {
  const SourceOutcomeRecord({
    required this.source,
    this.jobs = const [],
    this.failure,
  });

  final JobSourceEnum source;
  final List<JobEntity> jobs;
  final Failure? failure;
}
