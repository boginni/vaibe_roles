import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/tracked_job_entity.dart';
import '../../domain/dto/enums/custom_job_status_enum.dart';
import '../../domain/dto/params/add_custom_job_params_entity.dart';
import '../../domain/repositories/job_tracking_repository.dart';
import 'add_job_store.dart';

class AddJobController {
  final JobTrackingRepository trackingRepository;
  final AddJobStore store;

  const AddJobController(
    this.trackingRepository, {
    required this.store,
  });

  void setStatus(CustomJobStatusEnum status) {
    store.state = AddJobStoreState.editing(
      store.state.form.copyWith(status: status),
    );
  }

  void setDate(DateTime date) {
    store.state = AddJobStoreState.editing(
      store.state.form.copyWith(date: date),
    );
  }

  Future<Result<TrackedJobEntity>> save({
    required String title,
    required String company,
    required String url,
    required String location,
  }) async {
    final form = store.state.form;
    store.state = AddJobStoreState.saving(form);

    final result = await trackingRepository.addCustomJob(
      AddCustomJobParamsEntity(
        title: title,
        company: company,
        url: url,
        location: location,
        status: form.status,
        date: form.date,
      ),
    );

    store.state = AddJobStoreState.editing(form);

    return result;
  }
}
