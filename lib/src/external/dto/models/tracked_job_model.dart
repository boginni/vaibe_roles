import 'package:job_radar_core/job_radar_core.dart';

import '../../../domain/dto/entities/tracked_job_entity.dart';

class TrackedJobModel extends TrackedJobEntity {
  const TrackedJobModel({
    required super.job,
    super.seenAt,
    super.savedAt,
    super.appliedAt,
  });

  factory TrackedJobModel.fromJson(Map<String, dynamic> json) {
    final job = json['job'] as Map<String, dynamic>? ?? const {};
    final sourceName = '${job['source']}';
    final source = JobSourceEnum.values.where((e) => e.name == sourceName);

    DateTime? date(Object? value) =>
        value == null ? null : DateTime.tryParse('$value');

    String text(Object? value) => value == null ? '' : '$value';

    return TrackedJobModel(
      job: JobEntity(
        id: text(job['id']),
        source: source.isEmpty ? JobSourceEnum.companyBoards : source.first,
        title: text(job['title']),
        company: text(job['company']),
        location: text(job['location']),
        url: text(job['url']),
        publishedAt: date(job['publishedAt']),
        description: '',
        isRemote: job['isRemote'] as bool?,
        salary: job['salary'] as String?,
        logoUrl: job['logoUrl'] as String?,
      ),
      seenAt: date(json['seenAt']),
      savedAt: date(json['savedAt']),
      appliedAt: date(json['appliedAt']),
    );
  }

  factory TrackedJobModel.fromEntity(TrackedJobEntity entity) {
    return TrackedJobModel(
      job: entity.job,
      seenAt: entity.seenAt,
      savedAt: entity.savedAt,
      appliedAt: entity.appliedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'job': {
        'id': job.id,
        'source': job.source.name,
        'title': job.title,
        'company': job.company,
        'location': job.location,
        'url': job.url,
        'publishedAt': job.publishedAt?.toIso8601String(),
        'isRemote': job.isRemote,
        'salary': job.salary,
        'logoUrl': job.logoUrl,
      },
      'seenAt': seenAt?.toIso8601String(),
      'savedAt': savedAt?.toIso8601String(),
      'appliedAt': appliedAt?.toIso8601String(),
    };
  }
}
