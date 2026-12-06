import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:job_radar_core/job_radar_core.dart';

import '../../../domain/errors/radar_check_too_soon_failure.dart';
import '../../app/components/job_list_tile_widget.dart';
import '../../sign_in/sign_in_route.dart';
import '../components/jobs_filters_component.dart';
import '../components/jobs_message_component.dart';
import '../components/jobs_summary_component.dart';
import '../components/radar_status_component.dart';
import '../controllers/jobs_controller.dart';
import '../controllers/jobs_filters.dart';
import '../controllers/jobs_store.dart';
import '../controllers/radar_status_store.dart';

class JobsPage extends StatefulWidget {
  const JobsPage({
    super.key,
    required this.controller,
  });

  final JobsController controller;

  @override
  State<JobsPage> createState() => _JobsPageState();
}

class _JobsPageState extends State<JobsPage> {
  JobsController get controller => widget.controller;

  JobsStore get store => controller.store;

  final searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (store.state is JobsStoreInitialState) {
        controller.load();
      }
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> onTapJob(JobEntity job) async {
    await _handle(
      controller.openJob(job),
      context.l10n.could_not_open_the_link,
    );
  }

  Future<void> onToggleSaved(JobEntity job) async {
    await _handle(controller.toggleSaved(job), context.l10n.unknown_error);
  }

  Future<void> onToggleApplied(JobEntity job) async {
    await _handle(controller.toggleApplied(job), context.l10n.unknown_error);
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

  Future<void> onCreateAccount() async {
    final upgraded = await context.pushRoute<bool>(
      SignInRoute(upgradeGuest: true),
    );

    if (upgraded ?? false) {
      await controller.load();
    }
  }

  Future<void> onSignOut({required bool isGuest}) async {
    if (isGuest) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(context.l10n.sign_out_of_guest_warning),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(context.l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(context.l10n.sign_out),
            ),
          ],
        ),
      );

      if (!(confirmed ?? false) || !mounted) {
        return;
      }
    }

    final result = await controller.signOut();

    if (!mounted) {
      return;
    }

    if (result.isFailure) {
      _showMessage(context.l10n.unknown_error);
      result.failure.throwError();
    }

    context.goToRoute(SignInRoute());
  }

  Future<void> onPause() async {
    await _handle(
      controller.radarStatusController.pause(),
      context.l10n.unknown_error,
    );
  }

  Future<void> onResume() async {
    await _handle(
      controller.radarStatusController.resume(),
      context.l10n.unknown_error,
    );
  }

  Future<void> onCheckNow() async {
    final result = await controller.checkNow();

    if (!mounted) {
      return;
    }

    if (result.isSuccess) {
      _showMessage(context.l10n.check_requested_runs_within_the_hour);
      return;
    }

    final failure = result.failure;

    if (failure case RadarCheckTooSoonFailure(:final nextAllowedAt?)) {
      _showMessage(
        context.l10n.checks_must_be_one_hour_apart_next_at_x(
          formatRadarTime(nextAllowedAt),
        ),
      );
      return;
    }

    _showMessage(context.l10n.unknown_error);
    failure.throwError();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void onClearFilters() {
    searchController.clear();
    controller.updateFilters(const JobsFilters());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.app_title),
        actions: [
          ValueListenableBuilder(
            valueListenable: controller.radarStatusController.store,
            builder: (context, radarState, child) {
              return switch (radarState) {
                RadarStatusStoreSuccessState(:final user) => PopupMenuButton(
                  icon: const Icon(Icons.account_circle_outlined),
                  itemBuilder: (context) => [
                    PopupMenuItem<void>(
                      enabled: false,
                      child: Text(
                        context.l10n.signed_in_as_x(
                          user.isGuest ? context.l10n.guest : user.email,
                        ),
                      ),
                    ),
                    if (user.isGuest)
                      PopupMenuItem<void>(
                        onTap: onCreateAccount,
                        child: Text(context.l10n.create_account),
                      ),
                    PopupMenuItem<void>(
                      onTap: () => onSignOut(isGuest: user.isGuest),
                      child: Text(context.l10n.sign_out),
                    ),
                  ],
                ),
                _ => const SizedBox.shrink(),
              };
            },
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: store,
        builder: (context, state, child) {
          return switch (state) {
            JobsStoreInitialState() || JobsStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            JobsStoreFailureState() => JobsMessageComponent(
              icon: Icons.cloud_off,
              message: context.l10n.could_not_load_jobs_from_any_source,
              actionLabel: context.l10n.try_again,
              onAction: controller.load,
            ),
            JobsStoreSuccessState() => _buildSuccess(state),
          };
        },
      ),
    );
  }

  Widget _buildSuccess(JobsStoreSuccessState state) {
    final jobs = state.visibleJobs;
    final now = DateTime.now();

    return RefreshIndicator(
      onRefresh: controller.load,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: ValueListenableBuilder(
              valueListenable: controller.radarStatusController.store,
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
              filters: state.filters,
              jobCountBySource: state.result.jobCountBySource,
              searchController: searchController,
              onChanged: controller.updateFilters,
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
                actionLabel: state.filters.isEmpty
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

                return JobListTileWidget(
                  job: job,
                  tracked: state.tracked[job.id],
                  now: now,
                  onTap: () => onTapJob(job),
                  onToggleSaved: () => onToggleSaved(job),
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
