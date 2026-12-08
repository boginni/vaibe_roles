import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../domain/dto/enums/custom_job_status_enum.dart';
import 'add_job_field_enum.dart';

class AddJobStore extends ChangeNotifier
    implements ValueListenable<AddJobStore> {
  AddJobStore({required DateTime today}) : _date = today;

  final titleController = TextEditingController();
  final companyController = TextEditingController();
  final urlController = TextEditingController();
  final locationController = TextEditingController();

  CustomJobStatusEnum _status = CustomJobStatusEnum.applied;
  DateTime _date;
  Set<AddJobFieldEnum> _missingFields = const {};
  bool _isSaving = false;

  CustomJobStatusEnum get status => _status;

  DateTime get date => _date;

  Set<AddJobFieldEnum> get missingFields => _missingFields;

  bool get isSaving => _isSaving;

  set status(CustomJobStatusEnum value) {
    _status = value;
    notifyListeners();
  }

  set date(DateTime value) {
    _date = value;
    notifyListeners();
  }

  set missingFields(Set<AddJobFieldEnum> value) {
    _missingFields = value;
    notifyListeners();
  }

  set isSaving(bool value) {
    _isSaving = value;
    notifyListeners();
  }

  @override
  AddJobStore get value => this;

  @override
  void dispose() {
    titleController.dispose();
    companyController.dispose();
    urlController.dispose();
    locationController.dispose();
    super.dispose();
  }
}
