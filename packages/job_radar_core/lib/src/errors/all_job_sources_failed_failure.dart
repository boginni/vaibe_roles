import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/enums/job_source_enum.dart';

class AllJobSourcesFailedFailure extends Failure {
  const AllJobSourcesFailedFailure(this.failures, super.stackTrace);

  final Map<JobSourceEnum, Failure> failures;

  @override
  bool get isFatal => false;

  @override
  String toString() {
    final sources = failures.keys.map((e) => e.name).join(', ');

    return 'AllJobSourcesFailedFailure: $sources';
  }
}
