import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:job_radar_core/job_radar_core.dart';

import '../../../domain/dto/entities/tracked_job_entity.dart';
import '../extensions/context_extensions.dart';
import 'info_label_widget.dart';

class JobInfoLabelsWidget extends StatelessWidget {
  const JobInfoLabelsWidget({
    super.key,
    required this.job,
    required this.tracked,
    required this.now,
  });

  final JobEntity job;
  final TrackedJobEntity? tracked;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final publishedAt = job.publishedAt;
    final salary = job.salary;
    final appliedAt = tracked?.appliedAt;
    final isSeen = tracked?.isSeen ?? false;
    final isDismissed = tracked?.isDismissed ?? false;
    final isSeenNotApplied = isSeen && appliedAt == null;
    final isMentionedInDescription =
        job.relevance == JobRelevanceEnum.keywordInDescription;
    final host = Uri.tryParse(job.url)?.host.replaceFirst('www.', '') ?? '';
    final manualSourceLabel = host.isEmpty
        ? context.l10n.added_by_you
        : '${context.l10n.via_x(host)} · ${context.l10n.added_by_you}';
    final sourceLabel = job.source == JobSourceEnum.manual
        ? manualSourceLabel
        : context.l10n.via_x(job.source.displayName);

    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        InfoLabelWidget(icon: Icons.public, text: sourceLabel),
        if (publishedAt != null)
          InfoLabelWidget(
            icon: Icons.schedule,
            text: context.l10n.x_days_ago(
              now.difference(publishedAt).inDays.clamp(0, 9999),
            ),
          ),
        if (job.isRemote == true)
          InfoLabelWidget(
            icon: Icons.home_work_outlined,
            text: context.l10n.remote,
          ),
        if (salary != null)
          InfoLabelWidget(icon: Icons.payments_outlined, text: salary),
        if (isMentionedInDescription)
          InfoLabelWidget(
            icon: Icons.manage_search,
            text: context.l10n.mentioned_in_description,
          ),
        if (isSeenNotApplied)
          InfoLabelWidget(
            icon: Icons.visibility_outlined,
            text: context.l10n.seen,
          ),
        if (isDismissed)
          InfoLabelWidget(
            icon: Icons.thumb_down_outlined,
            text: context.l10n.not_a_fit,
          ),
        if (appliedAt != null)
          InfoLabelWidget(
            icon: Icons.task_alt,
            color: context.colorScheme.primary,
            text: context.l10n.applied_x(
              context.l10n.x_days_ago(
                now.difference(appliedAt).inDays.clamp(0, 9999),
              ),
            ),
          ),
      ],
    );
  }
}
