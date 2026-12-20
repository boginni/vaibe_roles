import '../entities/job_entity.dart';
import '../enums/job_source_enum.dart';
import '../../utils/json_reader.dart';

class GithubVagasJobModel extends JobEntity {
  const GithubVagasJobModel({
    required super.id,
    required super.source,
    required super.title,
    required super.company,
    required super.location,
    required super.url,
    required super.publishedAt,
    required super.description,
    super.tags,
    super.isRemote,
    super.salary,
    super.logoUrl,
  });

  static final _locationPrefix = RegExp(r'^\s*\[([^\]]+)\]\s*');
  static final _companySuffix = RegExp(r'\s(?:na|no|at|@)\s+([^\[\]|]+)$');

  factory GithubVagasJobModel.fromJson(Map<String, dynamic> json) {
    final rawTitle = JsonReader.string(json['title']);
    final location = _locationPrefix.firstMatch(rawTitle)?.group(1) ?? '';
    final title = rawTitle.replaceFirst(_locationPrefix, '');
    final labels = json['labels'] is List ? json['labels'] as List : const [];
    final labelNames = labels
        .whereType<Map<String, dynamic>>()
        .map((e) => JsonReader.string(e['name']))
        .where((element) => element.isNotEmpty)
        .toList();
    final remoteHint = '$location ${labelNames.join(' ')}'.toLowerCase();

    return GithubVagasJobModel(
      id: '${JobSourceEnum.githubVagas.name}:${JsonReader.string(json['id'])}',
      source: JobSourceEnum.githubVagas,
      title: title,
      company: _companySuffix.firstMatch(title)?.group(1)?.trim() ?? '',
      location: location,
      url: JsonReader.string(json['html_url']),
      publishedAt: JsonReader.isoDate(json['created_at']),
      description: JsonReader.string(json['body']),
      tags: labelNames,
      isRemote: remoteHint.contains('remot'),
    );
  }
}
