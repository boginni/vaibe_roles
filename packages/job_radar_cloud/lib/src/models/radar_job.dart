import 'package:job_radar_core/job_radar_core.dart';

import 'job_fields.dart';

class RadarJob {
  const RadarJob({
    required this.job,
    required this.firstSeenAt,
    required this.lastSeenAt,
    required this.isActive,
  });

  final JobEntity job;
  final DateTime firstSeenAt;
  final DateTime lastSeenAt;
  final bool isActive;

  factory RadarJob.fromFields(Map<String, Object?> fields) {
    DateTime date(String fieldName) => fields[fieldName] is DateTime
        ? fields[fieldName]! as DateTime
        : DateTime.utc(1970);

    return RadarJob(
      job: JobFields.fromFields(fields),
      firstSeenAt: date('firstSeenAt'),
      lastSeenAt: date('lastSeenAt'),
      isActive: fields['isActive'] != false,
    );
  }

  Map<String, Object?> toFields() {
    return {
      ...JobFields.toFields(job),
      'firstSeenAt': firstSeenAt.toUtc(),
      'lastSeenAt': lastSeenAt.toUtc(),
      'isActive': isActive,
    };
  }
}
