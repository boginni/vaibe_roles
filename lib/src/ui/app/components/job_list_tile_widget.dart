import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:job_radar_core/job_radar_core.dart';

import '../../../domain/dto/entities/tracked_job_entity.dart';
import '../extensions/context_extensions.dart';
import 'job_info_labels_widget.dart';
import 'job_tile_header_widget.dart';

class JobListTileWidget extends StatelessWidget {
  const JobListTileWidget({
    super.key,
    required this.job,
    required this.tracked,
    required this.now,
    required this.onTap,
    required this.onToggleSaved,
    required this.onToggleApplied,
    this.onToggleDismissed,
  });

  final JobEntity job;
  final TrackedJobEntity? tracked;
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback onToggleSaved;
  final VoidCallback onToggleApplied;
  final VoidCallback? onToggleDismissed;

  @override
  Widget build(BuildContext context) {
    final toggleDismissed = onToggleDismissed;
    final isSeen = tracked?.isSeen ?? false;
    final isSaved = tracked?.isSaved ?? false;
    final appliedAt = tracked?.appliedAt;
    final isDismissed = tracked?.isDismissed ?? false;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              JobTileHeaderWidget(job: job, isSeen: isSeen),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: JobInfoLabelsWidget(
                      job: job,
                      tracked: tracked,
                      now: now,
                    ),
                  ),
                  if (toggleDismissed != null)
                    IconButton(
                      tooltip: isDismissed
                          ? context.l10n.show_in_feed_again
                          : context.l10n.not_a_fit,
                      isSelected: isDismissed,
                      icon: const Icon(Icons.thumb_down_outlined),
                      selectedIcon: const Icon(Icons.thumb_down),
                      onPressed: toggleDismissed,
                    ),
                  IconButton(
                    tooltip: appliedAt != null
                        ? context.l10n.unmark_as_applied
                        : context.l10n.mark_as_applied,
                    isSelected: appliedAt != null,
                    icon: const Icon(Icons.task_alt_outlined),
                    selectedIcon: Icon(
                      Icons.task_alt,
                      color: context.colorScheme.primary,
                    ),
                    onPressed: onToggleApplied,
                  ),
                  IconButton(
                    tooltip: isSaved
                        ? context.l10n.remove_from_saved
                        : context.l10n.save,
                    isSelected: isSaved,
                    icon: const Icon(Icons.bookmark_border),
                    selectedIcon: Icon(
                      Icons.bookmark,
                      color: context.colorScheme.primary,
                    ),
                    onPressed: onToggleSaved,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
