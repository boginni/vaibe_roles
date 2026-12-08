import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:job_radar_core/job_radar_core.dart';

import '../../../domain/dto/entities/tracked_job_entity.dart';
import '../extensions/context_extensions.dart';
import 'job_logo_widget.dart';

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

  String _sourceLabel(BuildContext context) {
    if (job.source != JobSourceEnum.manual) {
      return context.l10n.via_x(job.source.displayName);
    }

    final host = Uri.tryParse(job.url)?.host.replaceFirst('www.', '') ?? '';

    return host.isEmpty
        ? context.l10n.added_by_you
        : '${context.l10n.via_x(host)} · ${context.l10n.added_by_you}';
  }

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      job.company,
      job.location,
    ].where((element) => element.isNotEmpty).join(' · ');
    final publishedAt = job.publishedAt;
    final isSeen = tracked?.isSeen ?? false;
    final isSaved = tracked?.isSaved ?? false;
    final appliedAt = tracked?.appliedAt;
    final isDismissed = tracked?.isDismissed ?? false;
    final mutedColor = context.colorScheme.onSurfaceVariant;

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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  JobLogoWidget(job: job),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job.title,
                          style: context.textTheme.titleMedium?.copyWith(
                            color: isSeen ? mutedColor : null,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (subtitle.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: mutedColor,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _InfoLabel(
                          icon: Icons.public,
                          text: _sourceLabel(context),
                        ),
                        if (publishedAt != null)
                          _InfoLabel(
                            icon: Icons.schedule,
                            text: context.l10n.x_days_ago(
                              now.difference(publishedAt).inDays.clamp(0, 9999),
                            ),
                          ),
                        if (job.isRemote == true)
                          _InfoLabel(
                            icon: Icons.home_work_outlined,
                            text: context.l10n.remote,
                          ),
                        if (job.salary case final salary?)
                          _InfoLabel(
                            icon: Icons.payments_outlined,
                            text: salary,
                          ),
                        if (job.relevance ==
                            JobRelevanceEnum.keywordInDescription)
                          _InfoLabel(
                            icon: Icons.manage_search,
                            text: context.l10n.mentioned_in_description,
                          ),
                        if (isSeen && appliedAt == null)
                          _InfoLabel(
                            icon: Icons.visibility_outlined,
                            text: context.l10n.seen,
                          ),
                        if (isDismissed)
                          _InfoLabel(
                            icon: Icons.thumb_down_outlined,
                            text: context.l10n.not_a_fit,
                          ),
                        if (appliedAt != null)
                          _InfoLabel(
                            icon: Icons.task_alt,
                            color: context.colorScheme.primary,
                            text: context.l10n.applied_x(
                              context.l10n.x_days_ago(
                                now.difference(appliedAt).inDays.clamp(0, 9999),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (onToggleDismissed case final onToggleDismissed?)
                    IconButton(
                      tooltip: isDismissed
                          ? context.l10n.show_in_feed_again
                          : context.l10n.not_a_fit,
                      isSelected: isDismissed,
                      icon: const Icon(Icons.thumb_down_outlined),
                      selectedIcon: const Icon(Icons.thumb_down),
                      onPressed: onToggleDismissed,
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

class _InfoLabel extends StatelessWidget {
  const _InfoLabel({
    required this.icon,
    required this.text,
    this.color,
  });

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? context.colorScheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          text,
          style: context.textTheme.labelMedium?.copyWith(color: color),
        ),
      ],
    );
  }
}
