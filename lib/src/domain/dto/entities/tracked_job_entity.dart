import 'package:job_radar_core/job_radar_core.dart';

class TrackedJobEntity {
  final JobEntity job;
  final DateTime? seenAt;
  final DateTime? savedAt;
  final DateTime? appliedAt;

  const TrackedJobEntity({
    required this.job,
    this.seenAt,
    this.savedAt,
    this.appliedAt,
  });

  bool get isSeen => seenAt != null;

  bool get isSaved => savedAt != null;

  bool get isApplied => appliedAt != null;

  bool get isEmpty => !isSeen && !isSaved && !isApplied;

  TrackedJobEntity copyWith({
    JobEntity? job,
    DateTime? Function()? seenAt,
    DateTime? Function()? savedAt,
    DateTime? Function()? appliedAt,
  }) {
    return TrackedJobEntity(
      job: job ?? this.job,
      seenAt: seenAt == null ? this.seenAt : seenAt(),
      savedAt: savedAt == null ? this.savedAt : savedAt(),
      appliedAt: appliedAt == null ? this.appliedAt : appliedAt(),
    );
  }
}
