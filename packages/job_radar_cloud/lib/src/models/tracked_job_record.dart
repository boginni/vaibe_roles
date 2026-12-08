import 'package:job_radar_core/job_radar_core.dart';

import 'job_fields.dart';

class TrackedJobRecord {
  const TrackedJobRecord({
    required this.job,
    this.seenAt,
    this.savedAt,
    this.appliedAt,
    this.dismissedAt,
  });

  final JobEntity job;
  final DateTime? seenAt;
  final DateTime? savedAt;
  final DateTime? appliedAt;
  final DateTime? dismissedAt;

  factory TrackedJobRecord.fromFields(Map<String, Object?> fields) {
    DateTime? date(String key) =>
        fields[key] is DateTime ? fields[key]! as DateTime : null;

    final job = fields['job'];

    return TrackedJobRecord(
      job: JobFields.fromFields(
        job is Map<String, Object?> ? job : const <String, Object?>{},
      ),
      seenAt: date('seenAt'),
      savedAt: date('savedAt'),
      appliedAt: date('appliedAt'),
      dismissedAt: date('dismissedAt'),
    );
  }

  Map<String, Object?> toFields() {
    return {
      'job': JobFields.toFields(job, withDescription: false),
      'seenAt': seenAt?.toUtc(),
      'savedAt': savedAt?.toUtc(),
      'appliedAt': appliedAt?.toUtc(),
      'dismissedAt': dismissedAt?.toUtc(),
    };
  }
}
