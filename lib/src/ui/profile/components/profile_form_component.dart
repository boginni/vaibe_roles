import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';

import '../controllers/profile_answer_store.dart';
import '../controllers/profile_form_store.dart';
import 'profile_answers_component.dart';
import 'profile_section_component.dart';

class ProfileFormComponent extends StatelessWidget {
  const ProfileFormComponent({
    super.key,
    required this.form,
    required this.onSave,
    required this.onAddAnswer,
    required this.onRemoveAnswer,
  });

  final ProfileFormStore form;
  final VoidCallback onSave;
  final VoidCallback onAddAnswer;
  final ValueSetter<ProfileAnswerStore> onRemoveAnswer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ValueListenableBuilder(
      valueListenable: form,
      builder: (context, form, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 24,
                children: [
                  Text(l10n.saved_in_your_account_never_submits),
                  ProfileSectionComponent(
                    title: l10n.personal_data,
                    controllers: form.fieldControllers,
                    fields: const [
                      ProfileFieldEnum.fullName,
                      ProfileFieldEnum.email,
                      ProfileFieldEnum.phone,
                      ProfileFieldEnum.birthDate,
                      ProfileFieldEnum.cpf,
                    ],
                  ),
                  ProfileSectionComponent(
                    title: l10n.address,
                    controllers: form.fieldControllers,
                    fields: const [
                      ProfileFieldEnum.country,
                      ProfileFieldEnum.state,
                      ProfileFieldEnum.city,
                      ProfileFieldEnum.address,
                      ProfileFieldEnum.postalCode,
                    ],
                  ),
                  ProfileSectionComponent(
                    title: l10n.links,
                    controllers: form.fieldControllers,
                    fields: const [
                      ProfileFieldEnum.linkedIn,
                      ProfileFieldEnum.gitHub,
                      ProfileFieldEnum.portfolio,
                    ],
                  ),
                  ProfileSectionComponent(
                    title: l10n.work,
                    controllers: form.fieldControllers,
                    fields: const [
                      ProfileFieldEnum.currentTitle,
                      ProfileFieldEnum.currentCompany,
                      ProfileFieldEnum.yearsOfExperience,
                      ProfileFieldEnum.englishLevel,
                      ProfileFieldEnum.salaryExpectation,
                      ProfileFieldEnum.availability,
                      ProfileFieldEnum.coverLetter,
                    ],
                  ),
                  ProfileAnswersComponent(
                    answers: form.answers,
                    onAdd: onAddAnswer,
                    onRemove: onRemoveAnswer,
                  ),
                  FilledButton.icon(
                    onPressed: form.isSaving ? null : onSave,
                    icon: const Icon(Icons.check),
                    label: Text(l10n.save),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
