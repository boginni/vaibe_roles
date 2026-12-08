import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/tracked_job_entity.dart';
import 'tracked_jobs_tab_enum.dart';

class TrackedJobsStore extends ChangeNotifier
    implements ValueListenable<TrackedJobsStoreState> {
  TrackedJobsStoreState _state = TrackedJobsStoreState.initial();
  TrackedJobsTabEnum _tab = TrackedJobsTabEnum.saved;

  TrackedJobsStoreState get state => _state;

  set state(TrackedJobsStoreState value) {
    _state = value;
    notifyListeners();
  }

  TrackedJobsTabEnum get tab => _tab;

  set tab(TrackedJobsTabEnum value) {
    _tab = value;
    notifyListeners();
  }

  @override
  TrackedJobsStoreState get value => _state;
}

sealed class TrackedJobsStoreState {
  const TrackedJobsStoreState();

  factory TrackedJobsStoreState.initial() = TrackedJobsStoreInitialState;

  factory TrackedJobsStoreState.loading() = TrackedJobsStoreLoadingState;

  factory TrackedJobsStoreState.failure(Failure failure) =
      TrackedJobsStoreFailureState;

  factory TrackedJobsStoreState.success(
    Map<String, TrackedJobEntity> tracked,
  ) = TrackedJobsStoreSuccessState;
}

class TrackedJobsStoreInitialState extends TrackedJobsStoreState {
  const TrackedJobsStoreInitialState();
}

class TrackedJobsStoreLoadingState extends TrackedJobsStoreState {
  const TrackedJobsStoreLoadingState();
}

class TrackedJobsStoreFailureState extends TrackedJobsStoreState {
  const TrackedJobsStoreFailureState(this.failure);

  final Failure failure;
}

class TrackedJobsStoreSuccessState extends TrackedJobsStoreState {
  TrackedJobsStoreSuccessState(this.tracked);

  final Map<String, TrackedJobEntity> tracked;

  late final List<TrackedJobEntity> savedJobs =
      tracked.values.where((e) => e.isSaved).toList()
        ..sort((a, b) => b.savedAt!.compareTo(a.savedAt!));

  late final List<TrackedJobEntity> appliedJobs =
      tracked.values.where((e) => e.isApplied).toList()
        ..sort((a, b) => b.appliedAt!.compareTo(a.appliedAt!));

  List<TrackedJobEntity> jobsIn(TrackedJobsTabEnum tab) => switch (tab) {
    TrackedJobsTabEnum.saved => savedJobs,
    TrackedJobsTabEnum.applied => appliedJobs,
  };
}
