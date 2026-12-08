import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/enums/custom_job_status_enum.dart';
import '../../add_job/add_job_route.dart';

import '../../app/components/job_list_tile_widget.dart';
import '../../app/extensions/context_extensions.dart';
import '../controllers/tracked_jobs_controller.dart';
import '../controllers/tracked_jobs_store.dart';
import '../controllers/tracked_jobs_tab_enum.dart';

class TrackedJobsPage extends StatefulWidget {
  const TrackedJobsPage({
    super.key,
    required this.controller,
  });

  final TrackedJobsController controller;

  @override
  State<TrackedJobsPage> createState() => _TrackedJobsPageState();
}

class _TrackedJobsPageState extends State<TrackedJobsPage> {
  TrackedJobsController get controller => widget.controller;

  TrackedJobsStore get store => controller.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (store.state is TrackedJobsStoreInitialState) {
        controller.load();
      }
    });
  }

  Future<void> _handle(Future<Result<void>> action, String message) async {
    final result = await action;

    if (result.isFailure) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }

      result.failure.throwError();
    }
  }

  Future<void> onAddJob() async {
    final status = await context.pushRoute<CustomJobStatusEnum>(AddJobRoute());

    if (status != null) {
      await controller.onJobAdded(switch (status) {
        CustomJobStatusEnum.applied => TrackedJobsTabEnum.applied,
        CustomJobStatusEnum.saved => TrackedJobsTabEnum.saved,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.my_jobs),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: onAddJob,
        icon: const Icon(Icons.add),
        label: Text(context.l10n.add_job),
      ),
      body: ValueListenableBuilder(
        valueListenable: store,
        builder: (context, state, child) {
          return switch (state) {
            TrackedJobsStoreInitialState() => const SizedBox.shrink(),
            TrackedJobsStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            TrackedJobsStoreFailureState() => Center(
              child: FilledButton.tonal(
                onPressed: controller.load,
                child: Text(context.l10n.try_again),
              ),
            ),
            TrackedJobsStoreSuccessState() => _buildSuccess(state),
          };
        },
      ),
    );
  }

  Widget _buildSuccess(TrackedJobsStoreSuccessState state) {
    final tab = store.tab;
    final jobs = state.jobsIn(tab);
    final now = DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: SegmentedButton<TrackedJobsTabEnum>(
            segments: [
              ButtonSegment(
                value: TrackedJobsTabEnum.saved,
                icon: const Icon(Icons.bookmark_outline),
                label: Text(
                  '${context.l10n.saved} (${state.savedJobs.length})',
                ),
              ),
              ButtonSegment(
                value: TrackedJobsTabEnum.applied,
                icon: const Icon(Icons.task_alt),
                label: Text(
                  '${context.l10n.applied} (${state.appliedJobs.length})',
                ),
              ),
            ],
            selected: {tab},
            onSelectionChanged: (value) => controller.selectTab(value.first),
          ),
        ),
        Expanded(
          child: jobs.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      switch (tab) {
                        TrackedJobsTabEnum.saved =>
                          context.l10n.no_saved_jobs_yet,
                        TrackedJobsTabEnum.applied =>
                          context.l10n.no_applications_yet,
                      },
                      textAlign: TextAlign.center,
                      style: context.textTheme.bodyLarge,
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: controller.load,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: jobs.length,
                    itemBuilder: (context, index) {
                      final tracked = jobs[index];

                      return JobListTileWidget(
                        job: tracked.job,
                        tracked: tracked,
                        now: now,
                        onTap: () => _handle(
                          controller.openJob(tracked),
                          context.l10n.could_not_open_the_link,
                        ),
                        onToggleSaved: () => _handle(
                          controller.toggleSaved(tracked),
                          context.l10n.unknown_error,
                        ),
                        onToggleApplied: () => _handle(
                          controller.toggleApplied(tracked),
                          context.l10n.unknown_error,
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}
