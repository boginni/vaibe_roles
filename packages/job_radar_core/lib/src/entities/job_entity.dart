import '../enums/job_relevance_enum.dart';
import '../enums/job_source_enum.dart';

class JobEntity {
  final String id;
  final JobSourceEnum source;
  final String title;
  final String company;
  final String location;
  final String url;
  final DateTime? publishedAt;
  final String description;
  final List<String> tags;
  final bool? isRemote;
  final String? salary;
  final String? logoUrl;
  final JobRelevanceEnum? relevance;

  const JobEntity({
    required this.id,
    required this.source,
    required this.title,
    required this.company,
    required this.location,
    required this.url,
    required this.publishedAt,
    required this.description,
    this.tags = const [],
    this.isRemote,
    this.salary,
    this.logoUrl,
    this.relevance,
  });

  JobEntity copyWith({
    JobRelevanceEnum? relevance,
  }) {
    return JobEntity(
      id: id,
      source: source,
      title: title,
      company: company,
      location: location,
      url: url,
      publishedAt: publishedAt,
      description: description,
      tags: tags,
      isRemote: isRemote,
      salary: salary,
      logoUrl: logoUrl,
      relevance: relevance ?? this.relevance,
    );
  }
}
