import 'package:job_radar_core/job_radar_core.dart';

import '../../../domain/dto/entities/tracked_job_entity.dart';

class JobsFiltersParams {
  const JobsFiltersParams({
    this.text = '',
    this.keywordInTitleOnly = false,
    this.remoteOnly = false,
    this.hideSeen = false,
    this.showDismissed = false,
    this.sources = const {},
  });

  final String text;
  final bool keywordInTitleOnly;
  final bool remoteOnly;
  final bool hideSeen;
  final bool showDismissed;
  final Set<JobSourceEnum> sources;

  bool get isEmpty =>
      text.trim().isEmpty &&
      !keywordInTitleOnly &&
      !remoteOnly &&
      !hideSeen &&
      !showDismissed &&
      sources.isEmpty;

  JobsFiltersParams copyWith({
    String? text,
    bool? keywordInTitleOnly,
    bool? remoteOnly,
    bool? hideSeen,
    bool? showDismissed,
    Set<JobSourceEnum>? sources,
  }) {
    return JobsFiltersParams(
      text: text ?? this.text,
      keywordInTitleOnly: keywordInTitleOnly ?? this.keywordInTitleOnly,
      remoteOnly: remoteOnly ?? this.remoteOnly,
      hideSeen: hideSeen ?? this.hideSeen,
      showDismissed: showDismissed ?? this.showDismissed,
      sources: sources ?? this.sources,
    );
  }

  bool matches(JobEntity job, TrackedJobEntity? tracked) {
    final isDismissed = tracked?.isDismissed ?? false;
    final isHiddenAsDismissed = isDismissed && showDismissed == false;
    final isSeenOrApplied =
        tracked != null && (tracked.isSeen || tracked.isApplied);
    final isFromOtherSource =
        sources.isNotEmpty && sources.contains(job.source) == false;

    if (isHiddenAsDismissed) {
      return false;
    }

    if (hideSeen && isSeenOrApplied) {
      return false;
    }

    if (keywordInTitleOnly &&
        job.relevance != JobRelevanceEnum.keywordInTitle) {
      return false;
    }

    if (remoteOnly && job.isRemote != true) {
      return false;
    }

    if (isFromOtherSource) {
      return false;
    }

    final query = text.trim().toLowerCase();

    if (query.isEmpty) {
      return true;
    }

    return '${job.title} ${job.company} ${job.location} ${job.tags.join(' ')}'
        .toLowerCase()
        .contains(query);
  }
}
