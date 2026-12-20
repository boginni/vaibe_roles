import 'package:app_template/src/domain/repositories/auth_repository.dart';
import 'package:app_template/src/domain/repositories/device_runtime_repository.dart';
import 'package:app_template/src/domain/repositories/job_tracking_repository.dart';
import 'package:app_template/src/domain/repositories/jobs_repository.dart';
import 'package:app_template/src/domain/repositories/radar_repository.dart';
import 'package:app_template/src/ui/jobs/controllers/jobs_controller.dart';
import 'package:app_template/src/ui/jobs/controllers/jobs_filters_params.dart';
import 'package:app_template/src/ui/jobs/controllers/jobs_store.dart';
import 'package:app_template/src/ui/jobs/controllers/radar_status_controller.dart';
import 'package:app_template/src/ui/jobs/controllers/radar_status_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:job_radar_core/job_radar_core.dart';

class FakeJobsRepository extends Fake implements JobsRepository {}

class FakeTrackingRepository extends Fake implements JobTrackingRepository {}

class FakeRuntimeRepository extends Fake implements DeviceRuntimeRepository {}

class FakeRadarRepository extends Fake implements RadarRepository {}

class FakeAuthRepository extends Fake implements AuthRepository {}

void main() {
  JobsController build(JobsStore store) {
    return JobsController(
      FakeJobsRepository(),
      FakeTrackingRepository(),
      FakeRuntimeRepository(),
      store: store,
      radarStatusController: RadarStatusController(
        FakeRadarRepository(),
        FakeAuthRepository(),
        store: RadarStatusStore(),
      ),
    );
  }

  JobsStoreSuccessState success() {
    return const JobsStoreSuccessState(
      JobSearchResultEntity(
        jobs: [],
        jobCountBySource: {},
        failedSources: {},
      ),
      tracked: {},
    );
  }

  test(
    'given a typed search and active filters '
    'when the filters are cleared '
    'then the search field and every filter are reset in the store',
    () {
      final store = JobsStore()
        ..searchController.text = 'senior'
        ..state = success()
        ..filters = const JobsFiltersParams(text: 'senior', remoteOnly: true);

      build(store).clearFilters();

      expect(store.searchController.text, isEmpty);
      expect(store.filters.isEmpty, isTrue);
    },
  );

  test(
    'given a typed search and active filters '
    'when only the search is cleared '
    'then the search field and text filter are reset and the rest is kept',
    () {
      final store = JobsStore()
        ..searchController.text = 'senior'
        ..state = success()
        ..filters = const JobsFiltersParams(text: 'senior', remoteOnly: true);

      build(store).clearSearch();

      expect(store.searchController.text, isEmpty);
      expect(store.filters.text, isEmpty);
      expect(store.filters.remoteOnly, isTrue);
    },
  );
}
