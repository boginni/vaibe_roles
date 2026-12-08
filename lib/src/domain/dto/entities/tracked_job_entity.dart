import 'package:job_radar_core/job_radar_core.dart';

class TrackedJobEntity {
  final JobEntity job;
  final DateTime? seenAt;
  final DateTime? savedAt;
  final DateTime? appliedAt;
  final DateTime? dismissedAt;

  const TrackedJobEntity({
    required this.job,
    this.seenAt,
    this.savedAt,
    this.appliedAt,
    this.dismissedAt,
  });

  bool get isSeen => seenAt != null;

  bool get isSaved => savedAt != null;

  bool get isApplied => appliedAt != null;

  bool get isDismissed => dismissedAt != null;

  bool get isEmpty => !isSeen && !isSaved && !isApplied && !isDismissed;

  TrackedJobEntity copyWith({
    JobEntity? job,
    DateTime? Function()? seenAt,
    DateTime? Function()? savedAt,
    DateTime? Function()? appliedAt,
    DateTime? Function()? dismissedAt,
  }) {
    return TrackedJobEntity(
      job: job ?? this.job,
      seenAt: seenAt == null ? this.seenAt : seenAt(),
      savedAt: savedAt == null ? this.savedAt : savedAt(),
      appliedAt: appliedAt == null ? this.appliedAt : appliedAt(),
      dismissedAt: dismissedAt == null ? this.dismissedAt : dismissedAt(),
    );
  }
}
