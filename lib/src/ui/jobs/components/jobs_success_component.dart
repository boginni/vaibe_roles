import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:job_radar_core/job_radar_core.dart';

import '../../app/components/job_list_tile_widget.dart';
import '../controllers/jobs_filters_params.dart';
import '../controllers/jobs_store.dart';
import '../controllers/radar_status_store.dart';
import 'jobs_filters_component.dart';
import 'jobs_message_component.dart';
import 'jobs_summary_component.dart';
import 'radar_status_component.dart';

class JobsSuccessComponent extends StatelessWidget {
  const JobsSuccessComponent({
    super.key,
    required this.state,
    required this.filters,
    required this.searchController,
    required this.radarStatusStore,
    required this.onRefresh,
    required this.onPause,
    required this.onResume,
    required this.onCheckNow,
    required this.onFiltersChanged,
    required this.onClearSearch,
    required this.onClearFilters,
    required this.onTapJob,
    required this.onToggleSaved,
    required this.onToggleApplied,
    required this.onToggleDismissed,
  });

  final JobsStoreSuccessState state;
  final JobsFiltersParams filters;
  final TextEditingController searchController;
  final RadarStatusStore radarStatusStore;
  final RefreshCallback onRefresh;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onCheckNow;
  final ValueChanged<JobsFiltersParams> onFiltersChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onClearFilters;
  final ValueChanged<JobEntity> onTapJob;
  final ValueChanged<JobEntity> onToggleSaved;
  final ValueChanged<JobEntity> onToggleApplied;
  final void Function(JobEntity job, {required bool wasDismissed})
  onToggleDismissed;

  @override
  Widget build(BuildContext context) {
    final jobs = state.visibleJobs(filters);
    final now = DateTime.now();

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: ValueListenableBuilder(
              valueListenable: radarStatusStore,
              builder: (context, radarState, child) {
                return RadarStatusComponent(
                  state: radarState,
                  onPause: onPause,
                  onResume: onResume,
                  onCheckNow: onCheckNow,
                );
              },
            ),
          ),
          SliverToBoxAdapter(
            child: JobsFiltersComponent(
              filters: filters,
              jobCountBySource: state.result.jobCountBySource,
              searchController: searchController,
              onChanged: onFiltersChanged,
              onClearSearch: onClearSearch,
            ),
          ),
          SliverToBoxAdapter(
            child: JobsSummaryComponent(
              visibleJobCount: jobs.length,
              failedSources: state.result.failedSources,
            ),
          ),
          if (jobs.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: JobsMessageComponent(
                icon: Icons.search_off,
                message: context.l10n.no_jobs_match_your_filters,
                actionLabel: filters.isEmpty
                    ? null
                    : context.l10n.clear_filters,
                onAction: onClearFilters,
              ),
            )
          else
            SliverList.builder(
              itemCount: jobs.length,
              itemBuilder: (context, index) {
                final job = jobs[index];
                final tracked = state.tracked[job.id];

                return JobListTileWidget(
                  job: job,
                  tracked: tracked,
                  now: now,
                  onTap: () => onTapJob(job),
                  onToggleSaved: () => onToggleSaved(job),
                  onToggleDismissed: () => onToggleDismissed(
                    job,
                    wasDismissed: tracked?.isDismissed ?? false,
                  ),
                  onToggleApplied: () => onToggleApplied(job),
                );
              },
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}
