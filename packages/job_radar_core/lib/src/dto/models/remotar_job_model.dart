import '../entities/job_entity.dart';
import '../enums/job_source_enum.dart';
import '../../utils/html_to_text.dart';
import '../../utils/json_reader.dart';

class RemotarJobModel extends JobEntity {
  const RemotarJobModel({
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

  factory RemotarJobModel.fromJson(Map<String, dynamic> json) {
    final id = JsonReader.string(json['id']);
    final type = JsonReader.string(json['type']);
    final externalLink = JsonReader.string(json['externalLink']);
    final companyDetails = json['company'] is Map<String, dynamic>
        ? json['company'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final displayName = JsonReader.string(json['companyDisplayName']);
    final tags = json['jobTags'] is List ? json['jobTags'] as List : const [];

    return RemotarJobModel(
      id: '${JobSourceEnum.remotar.name}:$id',
      source: JobSourceEnum.remotar,
      title: JsonReader.string(json['title']),
      company: displayName.isNotEmpty
          ? displayName
          : JsonReader.string(companyDetails['name']),
      location: type,
      url: externalLink.isNotEmpty
          ? externalLink
          : 'https://remotar.com.br/job/$id',
      publishedAt: JsonReader.isoDate(json['createdAt']),
      description: HtmlToText.convert(
        '${JsonReader.string(json['description'])}\n'
        '${JsonReader.string(json['moreInfos'])}',
      ),
      tags: tags
          .whereType<Map<String, dynamic>>()
          .map((e) => e['tag'])
          .whereType<Map<String, dynamic>>()
          .map((e) => JsonReader.string(e['name']))
          .where((element) => element.isNotEmpty)
          .toList(),
      isRemote: type == 'remote',
    );
  }
}
