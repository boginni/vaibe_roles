import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/tracked_job_entity.dart';
import '../../../domain/dto/enums/custom_job_status_enum.dart';
import '../../add_job/add_job_route.dart';
import '../components/tracked_jobs_success_component.dart';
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

  Future<void> onOpenJob(TrackedJobEntity tracked) async {
    await _handleResult(
      controller.openJob(tracked),
      context.l10n.could_not_open_the_link,
    );
  }

  Future<void> onToggleSaved(TrackedJobEntity tracked) async {
    await _handleResult(
      controller.toggleSaved(tracked),
      context.l10n.unknown_error,
    );
  }

  Future<void> onToggleApplied(TrackedJobEntity tracked) async {
    await _handleResult(
      controller.toggleApplied(tracked),
      context.l10n.unknown_error,
    );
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
            TrackedJobsStoreSuccessState() => TrackedJobsSuccessComponent(
              state: state,
              tab: store.tab,
              onTabSelected: controller.selectTab,
              onRefresh: controller.load,
              onOpenJob: onOpenJob,
              onToggleSaved: onToggleSaved,
              onToggleApplied: onToggleApplied,
            ),
          };
        },
      ),
    );
  }
}
