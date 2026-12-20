import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';

import '../../../domain/repositories/candidate_profile_repository.dart';
import 'profile_answer_store.dart';
import 'profile_form_store.dart';
import 'profile_store.dart';

class ProfileController {
  final CandidateProfileRepository profileRepository;
  final ProfileStore store;

  const ProfileController(
    this.profileRepository, {
    required this.store,
  });

  Future<void> load() async {
    store.state = ProfileStoreState.loading();

    final result = await profileRepository.getProfile();

    if (result.isFailure) {
      store.state = ProfileStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = ProfileStoreState.success(ProfileFormStore(result.success));
  }

  void addAnswer(ProfileFormStore form) {
    form.answers = [...form.answers, ProfileAnswerStore()];
  }

  void removeAnswer(ProfileFormStore form, ProfileAnswerStore answer) {
    form.answers = form.answers
        .where((formAnswer) => formAnswer != answer)
        .toList();
  }

  Future<Result<void>> save(ProfileFormStore form) async {
    form.isSaving = true;

    final result = await profileRepository.saveProfile(
      CandidateProfile(
        values: {
          for (final fieldController in form.fieldControllers.entries)
            fieldController.key: fieldController.value.text,
        },
        answers: [
          for (final answer in form.answers)
            ProfileAnswer(
              question: answer.questionController.text,
              answer: answer.answerController.text,
            ),
        ],
      ),
    );

    form.isSaving = false;

    return result;
  }
}
