import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/tracked_job_entity.dart';
import '../../domain/dto/enums/custom_job_status_enum.dart';
import '../../domain/dto/params/add_custom_job_params_entity.dart';
import '../../domain/repositories/job_tracking_repository.dart';
import 'add_job_field_enum.dart';
import 'add_job_store.dart';

class AddJobController {
  final JobTrackingRepository trackingRepository;
  final AddJobStore store;

  const AddJobController(
    this.trackingRepository, {
    required this.store,
  });

  void setStatus(CustomJobStatusEnum status) {
    store.status = status;
  }

  void setDate(DateTime date) {
    store.date = date;
  }

  bool validate() {
    final missingFields = {
      if (store.titleController.text.trim().isEmpty) AddJobFieldEnum.title,
      if (store.companyController.text.trim().isEmpty) AddJobFieldEnum.company,
    };

    store.missingFields = missingFields;

    return missingFields.isEmpty;
  }

  Future<Result<TrackedJobEntity>> save() async {
    store.isSaving = true;

    final result = await trackingRepository.addCustomJob(
      AddCustomJobParamsEntity(
        title: store.titleController.text,
        company: store.companyController.text,
        url: store.urlController.text,
        location: store.locationController.text,
        status: store.status,
        date: store.date,
      ),
    );

    store.isSaving = false;

    return result;
  }
}
