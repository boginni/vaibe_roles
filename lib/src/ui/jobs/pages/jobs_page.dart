import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:job_radar_core/job_radar_core.dart';

import '../../../domain/errors/radar_check_too_soon_failure.dart';
import '../../settings/settings_route.dart';
import '../components/jobs_message_component.dart';
import '../components/jobs_success_component.dart';
import '../components/radar_status_component.dart';
import '../controllers/jobs_controller.dart';
import '../controllers/jobs_store.dart';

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
    store.dispose();
    super.dispose();
  }

  Future<void> onTapJob(JobEntity job) async {
    await _handleResult(
      controller.openJob(job),
      context.l10n.could_not_open_the_link,
    );
  }

  Future<void> onToggleSaved(JobEntity job) async {
    await _handleResult(
      controller.toggleSaved(job),
      context.l10n.unknown_error,
    );
  }

  Future<void> onToggleApplied(JobEntity job) async {
    await _handleResult(
      controller.toggleApplied(job),
      context.l10n.unknown_error,
    );
  }

  Future<void> onToggleDismissed(
    JobEntity job, {
    required bool wasDismissed,
  }) async {
    await _handleResult(
      controller.toggleDismissed(job),
      context.l10n.unknown_error,
    );

    if (wasDismissed || !mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(context.l10n.hidden_from_your_feed),
          action: SnackBarAction(
            label: context.l10n.undo,
            onPressed: () => _handleResult(
              controller.toggleDismissed(job),
              context.l10n.unknown_error,
            ),
          ),
        ),
      );
  }

  Future<void> _handleResult(
    Future<Result<void>> action,
    String message,
  ) async {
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

  Future<void> onPause() async {
    await _handleResult(
      controller.radarStatusController.pause(),
      context.l10n.unknown_error,
    );
  }

  Future<void> onResume() async {
    await _handleResult(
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.app_title),
        actions: [
          IconButton(
            tooltip: context.l10n.settings,
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => context.pushRoute(SettingsRoute()),
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: store,
        builder: (context, state, child) {
          return switch (state) {
            JobsStoreInitialState() => const SizedBox.shrink(),
            JobsStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            JobsStoreFailureState() => JobsMessageComponent(
              icon: Icons.cloud_off,
              message: context.l10n.could_not_load_jobs_from_any_source,
              actionLabel: context.l10n.try_again,
              onAction: controller.load,
            ),
            JobsStoreSuccessState() => JobsSuccessComponent(
              state: state,
              filters: store.filters,
              searchController: store.searchController,
              radarStatusStore: controller.radarStatusController.store,
              onRefresh: controller.load,
              onPause: onPause,
              onResume: onResume,
              onCheckNow: onCheckNow,
              onFiltersChanged: controller.updateFilters,
              onClearSearch: controller.clearSearch,
              onClearFilters: controller.clearFilters,
              onTapJob: onTapJob,
              onToggleSaved: onToggleSaved,
              onToggleApplied: onToggleApplied,
              onToggleDismissed: onToggleDismissed,
            ),
          };
        },
      ),
    );
  }
}
