import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:job_radar_core/job_radar_core.dart';

import '../../../domain/dto/entities/tracked_job_entity.dart';

import 'jobs_filters.dart';

class JobsStore extends ChangeNotifier
    implements ValueListenable<JobsStoreState> {
  final searchController = TextEditingController();

  JobsStoreState _state = JobsStoreState.initial();

  JobsStoreState get state => _state;

  set state(JobsStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  JobsStoreState get value => _state;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}

sealed class JobsStoreState {
  const JobsStoreState();

  factory JobsStoreState.initial() = JobsStoreInitialState;

  factory JobsStoreState.loading() = JobsStoreLoadingState;

  factory JobsStoreState.failure(Failure failure) = JobsStoreFailureState;

  factory JobsStoreState.success(
    JobSearchResultEntity result, {
    required JobsFilters filters,
    required Map<String, TrackedJobEntity> tracked,
  }) = JobsStoreSuccessState;
}

class JobsStoreInitialState extends JobsStoreState {
  const JobsStoreInitialState();
}

class JobsStoreLoadingState extends JobsStoreState {
  const JobsStoreLoadingState();
}

class JobsStoreFailureState extends JobsStoreState {
  const JobsStoreFailureState(this.failure);

  final Failure failure;
}

class JobsStoreSuccessState extends JobsStoreState {
  JobsStoreSuccessState(
    this.result, {
    required this.filters,
    required this.tracked,
  });

  final JobSearchResultEntity result;
  final JobsFilters filters;
  final Map<String, TrackedJobEntity> tracked;

  JobsStoreSuccessState copyWith({
    JobsFilters? filters,
    Map<String, TrackedJobEntity>? tracked,
  }) {
    return JobsStoreSuccessState(
      result,
      filters: filters ?? this.filters,
      tracked: tracked ?? this.tracked,
    );
  }

  late final List<JobEntity> visibleJobs = result.jobs
      .where((job) => filters.matches(job, tracked[job.id]))
      .toList();
}
