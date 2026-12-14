import 'package:flutter/widgets.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';

class ProfileAnswerStore {
  ProfileAnswerStore({this.initial});

  final ProfileAnswer? initial;

  late final questionController = TextEditingController(
    text: initial?.question,
  );
  late final answerController = TextEditingController(text: initial?.answer);

  void dispose() {
    questionController.dispose();
    answerController.dispose();
  }
}
