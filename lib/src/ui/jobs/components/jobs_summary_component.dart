import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';
import 'package:job_radar_core/job_radar_core.dart';

import '../../app/extensions/context_extensions.dart';

class JobsSummaryComponent extends StatelessWidget {
  const JobsSummaryComponent({
    super.key,
    required this.visibleJobCount,
    required this.failedSources,
  });

  final int visibleJobCount;
  final Map<JobSourceEnum, Failure> failedSources;

  void _showFailedSources(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final sourceFailure in failedSources.entries)
                ListTile(
                  leading: const Icon(Icons.cloud_off),
                  title: Text(
                    '${sourceFailure.key.displayName} ${context.l10n.failed}',
                  ),
                  subtitle: Text(
                    sourceFailure.value.toString(),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.l10n.x_jobs(visibleJobCount),
              style: context.textTheme.titleSmall,
            ),
          ),
          if (failedSources.isNotEmpty)
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: context.colorScheme.error,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              icon: const Icon(Icons.warning_amber, size: 18),
              label: Text(context.l10n.x_sources_failed(failedSources.length)),
              onPressed: () => _showFailedSources(context),
            ),
        ],
      ),
    );
  }
}
