import 'package:flutter/foundation.dart';

import '../../domain/dto/enums/custom_job_status_enum.dart';

class AddJobStore extends ChangeNotifier
    implements ValueListenable<AddJobStoreState> {
  AddJobStore({required DateTime today})
    : _state = AddJobStoreState.editing(
        AddJobForm(status: CustomJobStatusEnum.applied, date: today),
      );

  AddJobStoreState _state;

  AddJobStoreState get state => _state;

  set state(AddJobStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  AddJobStoreState get value => _state;
}

class AddJobForm {
  const AddJobForm({
    required this.status,
    required this.date,
  });

  final CustomJobStatusEnum status;
  final DateTime date;

  AddJobForm copyWith({CustomJobStatusEnum? status, DateTime? date}) {
    return AddJobForm(
      status: status ?? this.status,
      date: date ?? this.date,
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
