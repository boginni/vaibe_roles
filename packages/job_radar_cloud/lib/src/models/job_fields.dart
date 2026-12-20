import 'package:job_radar_core/job_radar_core.dart';

abstract final class JobFields {
  static const maxDescriptionLength = 6000;

  static Map<String, Object?> toFields(
    JobEntity job, {
    bool shouldIncludeDescription = true,
  }) {
    final description = shouldIncludeDescription ? job.description : '';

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
    String text(String fieldName) =>
        fields[fieldName] is String ? fields[fieldName]! as String : '';

    String? optionalText(String fieldName) =>
        fields[fieldName] is String ? fields[fieldName]! as String : null;

    final sources = JobSourceEnum.values.where(
      (source) => source.name == text('source'),
    );
    final relevances = JobRelevanceEnum.values.where(
      (relevance) => relevance.name == text('relevance'),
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
