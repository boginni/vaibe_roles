import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';

import '../../app/extensions/context_extensions.dart';

class ProfileSectionComponent extends StatelessWidget {
  const ProfileSectionComponent({
    super.key,
    required this.title,
    required this.fields,
    required this.controllers,
  });

  final String title;
  final List<ProfileFieldEnum> fields;
  final Map<ProfileFieldEnum, TextEditingController> controllers;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(title, style: context.textTheme.titleMedium),

        for (final field in fields)
          TextField(
            controller: controllers[field],
            keyboardType: _keyboardType(field),
            minLines: field == ProfileFieldEnum.coverLetter ? 4 : 1,
            maxLines: field == ProfileFieldEnum.coverLetter ? 12 : 1,
            decoration: InputDecoration(labelText: _fieldLabel(context, field)),
          ),
      ],
    );
  }

  TextInputType? _keyboardType(ProfileFieldEnum field) {
    return switch (field) {
      ProfileFieldEnum.email => TextInputType.emailAddress,
      ProfileFieldEnum.phone => TextInputType.phone,
      ProfileFieldEnum.linkedIn ||
      ProfileFieldEnum.gitHub ||
      ProfileFieldEnum.portfolio => TextInputType.url,
      ProfileFieldEnum.coverLetter => TextInputType.multiline,
      _ => null,
    };
  }

  String _fieldLabel(BuildContext context, ProfileFieldEnum field) {
    final l10n = context.l10n;

    return switch (field) {
      ProfileFieldEnum.fullName => l10n.full_name,
      ProfileFieldEnum.email => l10n.email,
      ProfileFieldEnum.phone => l10n.phone_with_country_code,
      ProfileFieldEnum.birthDate => l10n.birth_date_day_month_year,
      ProfileFieldEnum.cpf => l10n.cpf,
      ProfileFieldEnum.country => l10n.country,
      ProfileFieldEnum.state => l10n.state,
      ProfileFieldEnum.city => l10n.city,
      ProfileFieldEnum.address => l10n.street_address,
      ProfileFieldEnum.postalCode => l10n.postal_code,
      ProfileFieldEnum.linkedIn => 'LinkedIn',
      ProfileFieldEnum.gitHub => 'GitHub',
      ProfileFieldEnum.portfolio => l10n.portfolio,
      ProfileFieldEnum.currentTitle => l10n.current_job_title,
      ProfileFieldEnum.currentCompany => l10n.current_company,
      ProfileFieldEnum.yearsOfExperience => l10n.years_of_experience,
      ProfileFieldEnum.englishLevel => l10n.english_level,
      ProfileFieldEnum.salaryExpectation => l10n.salary_expectation,
      ProfileFieldEnum.availability => l10n.availability_to_start,
      ProfileFieldEnum.coverLetter => l10n.cover_letter,
    };
  }
}
