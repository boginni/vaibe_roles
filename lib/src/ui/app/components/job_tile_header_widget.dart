import 'package:flutter/material.dart';
import 'package:job_radar_core/job_radar_core.dart';

import '../extensions/context_extensions.dart';
import 'job_logo_widget.dart';

class JobTileHeaderWidget extends StatelessWidget {
  const JobTileHeaderWidget({
    super.key,
    required this.job,
    required this.isSeen,
  });

  final JobEntity job;
  final bool isSeen;

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      job.company,
      job.location,
    ].where((element) => element.isNotEmpty).join(' · ');
    final mutedColor = context.colorScheme.onSurfaceVariant;

    return Row(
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
    );
  }
}
