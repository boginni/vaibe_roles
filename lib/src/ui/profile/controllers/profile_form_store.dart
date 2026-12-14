import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';

import 'profile_answer_store.dart';

class ProfileFormStore extends ChangeNotifier
    implements ValueListenable<ProfileFormStore> {
  ProfileFormStore(this.profile);

  final CandidateProfile profile;

  late final fieldControllers = {
    for (final field in ProfileFieldEnum.values)
      field: TextEditingController(text: profile.values[field]),
  };

  late List<ProfileAnswerStore> _answers = [
    for (final answer in profile.answers) ProfileAnswerStore(initial: answer),
  ];

  bool _isSaving = false;

  List<ProfileAnswerStore> get answers => _answers;

  bool get isSaving => _isSaving;

  set answers(List<ProfileAnswerStore> value) {
    _answers = value;
    notifyListeners();
  }

  set isSaving(bool value) {
    _isSaving = value;
    notifyListeners();
  }

  @override
  ProfileFormStore get value => this;

  @override
  void dispose() {
    for (final controller in fieldControllers.values) {
      controller.dispose();
    }

    for (final answer in _answers) {
      answer.dispose();
    }

    super.dispose();
  }
}
