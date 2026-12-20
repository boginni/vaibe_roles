import 'package:job_radar_cloud/job_radar_cloud.dart';
import 'package:job_radar_core/job_radar_core.dart';

import '../../../domain/dto/entities/tracked_job_entity.dart';

class TrackedJobModel extends TrackedJobEntity {
  const TrackedJobModel({
    required super.job,
    super.seenAt,
    super.savedAt,
    super.appliedAt,
    super.dismissedAt,
  });

  factory TrackedJobModel.fromRecord(TrackedJobRecord record) {
    return TrackedJobModel(
      job: record.job,
      seenAt: record.seenAt?.toLocal(),
      savedAt: record.savedAt?.toLocal(),
      appliedAt: record.appliedAt?.toLocal(),
      dismissedAt: record.dismissedAt?.toLocal(),
    );
  }

  factory TrackedJobModel.snapshot(TrackedJobEntity tracked) {
    final job = tracked.job;

    return TrackedJobModel(
      job: JobEntity(
        id: job.id,
        source: job.source,
        title: job.title,
        company: job.company,
        location: job.location,
        url: job.url,
        publishedAt: job.publishedAt,
        description: '',
        isRemote: job.isRemote,
        salary: job.salary,
        logoUrl: job.logoUrl,
      ),
      seenAt: tracked.seenAt,
      savedAt: tracked.savedAt,
      appliedAt: tracked.appliedAt,
      dismissedAt: tracked.dismissedAt,
    );
  }

  TrackedJobRecord toRecord() {
    return TrackedJobRecord(
      job: job,
      seenAt: seenAt,
      savedAt: savedAt,
      appliedAt: appliedAt,
      dismissedAt: dismissedAt,
    );
  }
}
