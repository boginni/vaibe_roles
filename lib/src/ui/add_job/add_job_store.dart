import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../domain/dto/enums/custom_job_status_enum.dart';

enum AddJobFieldEnum {
  title,
  company,
}

class AddJobStore extends ChangeNotifier
    implements ValueListenable<AddJobStoreState> {
  AddJobStore({required DateTime today})
    : _state = AddJobStoreState.editing(
        AddJobForm(status: CustomJobStatusEnum.applied, date: today),
      );

  final titleController = TextEditingController();
  final companyController = TextEditingController();
  final urlController = TextEditingController();
  final locationController = TextEditingController();

  AddJobStoreState _state;

  AddJobStoreState get state => _state;

  set state(AddJobStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  AddJobStoreState get value => _state;

  @override
  void dispose() {
    titleController.dispose();
    companyController.dispose();
    urlController.dispose();
    locationController.dispose();
    super.dispose();
  }
}

class AddJobForm {
  const AddJobForm({
    required this.status,
    required this.date,
    this.missingFields = const {},
  });

  final CustomJobStatusEnum status;
  final DateTime date;
  final Set<AddJobFieldEnum> missingFields;

  AddJobForm copyWith({
    CustomJobStatusEnum? status,
    DateTime? date,
    Set<AddJobFieldEnum>? missingFields,
  }) {
    return AddJobForm(
      status: status ?? this.status,
      date: date ?? this.date,
      missingFields: missingFields ?? this.missingFields,
    );
  }
}

sealed class AddJobStoreState {
  const AddJobStoreState(this.form);

  final AddJobForm form;

  factory AddJobStoreState.editing(AddJobForm form) = AddJobStoreEditingState;

  factory AddJobStoreState.saving(AddJobForm form) = AddJobStoreSavingState;
}

class AddJobStoreEditingState extends AddJobStoreState {
  const AddJobStoreEditingState(super.form);
}

class AddJobStoreSavingState extends AddJobStoreState {
  const AddJobStoreSavingState(super.form);
}
