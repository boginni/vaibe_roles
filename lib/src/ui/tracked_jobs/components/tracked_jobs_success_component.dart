import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/tracked_job_entity.dart';
import '../../app/components/job_list_tile_widget.dart';
import '../../app/extensions/context_extensions.dart';
import '../controllers/tracked_jobs_store.dart';
import '../controllers/tracked_jobs_tab_enum.dart';

class TrackedJobsSuccessComponent extends StatelessWidget {
  const TrackedJobsSuccessComponent({
    super.key,
    required this.state,
    required this.tab,
    required this.onTabSelected,
    required this.onRefresh,
    required this.onOpenJob,
    required this.onToggleSaved,
    required this.onToggleApplied,
  });

  final TrackedJobsStoreSuccessState state;
  final TrackedJobsTabEnum tab;
  final ValueChanged<TrackedJobsTabEnum> onTabSelected;
  final RefreshCallback onRefresh;
  final ValueChanged<TrackedJobEntity> onOpenJob;
  final ValueChanged<TrackedJobEntity> onToggleSaved;
  final ValueChanged<TrackedJobEntity> onToggleApplied;

  @override
  Widget build(BuildContext context) {
    final jobs = state.jobsIn(tab);
    final now = DateTime.now();
    final emptyMessage = switch (tab) {
      TrackedJobsTabEnum.saved => context.l10n.no_saved_jobs_yet,
      TrackedJobsTabEnum.applied => context.l10n.no_applications_yet,
    };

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
            onSelectionChanged: (tabs) => onTabSelected(tabs.first),
          ),
        ),
        Expanded(
          child: jobs.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      emptyMessage,
                      textAlign: TextAlign.center,
                      style: context.textTheme.bodyLarge,
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: onRefresh,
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
                        onTap: () => onOpenJob(tracked),
                        onToggleSaved: () => onToggleSaved(tracked),
                        onToggleApplied: () => onToggleApplied(tracked),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}
