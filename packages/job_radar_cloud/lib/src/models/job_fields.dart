import 'package:job_radar_core/job_radar_core.dart';

abstract final class JobFields {
  static const maxDescriptionLength = 6000;

  static Map<String, Object?> toFields(
    JobEntity job, {
    bool withDescription = true,
  }) {
    final description = withDescription ? job.description : '';

    return {
      'id': job.id,
      'source': job.source.name,
      'title': job.title,
      'company': job.company,
      'location': job.location,
      'url': job.url,
      'publishedAt': job.publishedAt?.toUtc(),
      'description': description.length > maxDescriptionLength
          ? description.substring(0, maxDescriptionLength)
          : description,
      'tags': job.tags,
      'isRemote': job.isRemote,
      'salary': job.salary,
      'logoUrl': job.logoUrl,
      'relevance': job.relevance?.name,
    };
  }

  static JobEntity fromFields(Map<String, Object?> fields) {
    String text(String key) =>
        fields[key] is String ? fields[key]! as String : '';

    String? optionalText(String key) =>
        fields[key] is String ? fields[key]! as String : null;

    final sources = JobSourceEnum.values.where((e) => e.name == text('source'));
    final relevances = JobRelevanceEnum.values.where(
      (e) => e.name == text('relevance'),
    );
    final tags = fields['tags'] is List ? fields['tags']! as List : const [];
    final publishedAt = fields['publishedAt'];

    return JobEntity(
      id: text('id'),
      source: sources.isEmpty ? JobSourceEnum.companyBoards : sources.first,
      title: text('title'),
      company: text('company'),
      location: text('location'),
      url: text('url'),
      publishedAt: publishedAt is DateTime
          ? publishedAt
          : DateTime.tryParse('${publishedAt ?? ''}')?.toUtc(),
      description: text('description'),
      tags: tags.whereType<String>().toList(),
      isRemote: fields['isRemote'] as bool?,
      salary: optionalText('salary'),
      logoUrl: optionalText('logoUrl'),
      relevance: relevances.isEmpty ? null : relevances.first,
    );
  }
}
