import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../domain/dto/enums/custom_job_status_enum.dart';
import '../app/extensions/context_extensions.dart';
import 'add_job_controller.dart';
import 'add_job_store.dart';

class AddJobPage extends StatefulWidget {
  const AddJobPage({
    super.key,
    required this.controller,
  });

  final AddJobController controller;

  @override
  State<AddJobPage> createState() => _AddJobPageState();
}

class _AddJobPageState extends State<AddJobPage> {
  AddJobController get controller => widget.controller;

  AddJobStore get store => controller.store;

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  String? _requiredError(AddJobForm form, AddJobFieldEnum field) {
    return form.missingFields.contains(field) ? context.l10n.required : null;
  }

  Future<void> onPickDate(DateTime current) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      controller.setDate(picked);
    }
  }

  Future<void> onSave() async {
    if (!controller.validate()) {
      return;
    }

    final result = await controller.save();

    if (!mounted) {
      return;
    }

    if (result.isFailure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.could_not_save_the_job)),
      );
      result.failure.throwError();
    }

    context.pop(store.state.form.status);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.add_job),
      ),
      body: ValueListenableBuilder(
        valueListenable: store,
        builder: (context, state, child) {
          final form = state.form;
          final isSaving = state is AddJobStoreSavingState;
          final date = MaterialLocalizations.of(
            context,
          ).formatMediumDate(form.date);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: store.titleController,
                autofocus: true,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: '${context.l10n.job_title} *',
                  errorText: _requiredError(form, AddJobFieldEnum.title),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: store.companyController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: '${context.l10n.company} *',
                  errorText: _requiredError(form, AddJobFieldEnum.company),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: store.urlController,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: context.l10n.link,
                  hintText: context.l10n.paste_the_job_link_linkedin_gupy,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: store.locationController,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: context.l10n.location,
                ),
              ),
              const SizedBox(height: 24),
              SegmentedButton<CustomJobStatusEnum>(
                segments: [
                  ButtonSegment(
                    value: CustomJobStatusEnum.applied,
                    icon: const Icon(Icons.task_alt),
                    label: Text(context.l10n.applied),
                  ),
                  ButtonSegment(
                    value: CustomJobStatusEnum.saved,
                    icon: const Icon(Icons.bookmark_outline),
                    label: Text(context.l10n.saved),
                  ),
                ],
                selected: {form.status},
                onSelectionChanged: (value) =>
                    controller.setStatus(value.first),
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event),
                title: Text(
                  switch (form.status) {
                    CustomJobStatusEnum.applied => context.l10n.applied_on_x(
                      date,
                    ),
                    CustomJobStatusEnum.saved => context.l10n.saved_on_x(
                      date,
                    ),
                  },
                  style: context.textTheme.bodyLarge,
                ),
                trailing: TextButton(
                  onPressed: () => onPickDate(form.date),
                  child: Text(context.l10n.change_date),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: isSaving ? null : onSave,
                icon: const Icon(Icons.check),
                label: Text(context.l10n.save),
              ),
            ],
          );
        },
      ),
    );
  }
}
