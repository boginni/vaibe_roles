import '../entities/job_entity.dart';
import '../enums/job_source_enum.dart';
import '../../utils/html_to_text.dart';
import '../../utils/json_reader.dart';

class RecruiteeJobModel extends JobEntity {
  const RecruiteeJobModel({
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

  factory RecruiteeJobModel.fromJson(
    Map<String, dynamic> json, {
    required String companyName,
  }) {
    final locations = json['locations'] is List
        ? json['locations'] as List
        : const [];

    return RecruiteeJobModel(
      id: '${JobSourceEnum.companyBoards.name}:recruitee:${JsonReader.string(json['id'])}',
      source: JobSourceEnum.companyBoards,
      title: JsonReader.string(json['title']),
      company: companyName,
      location: locations.isEmpty
          ? JsonReader.string(json['location'])
          : locations
                .whereType<Map<String, dynamic>>()
                .map((e) => JsonReader.string(e['name']))
                .where((element) => element.isNotEmpty)
                .join(', '),
      url: JsonReader.string(json['careers_url']),
      publishedAt: JsonReader.isoDate(
        JsonReader.string(json['published_at']).replaceFirst(' UTC', 'Z'),
      ),
      description: HtmlToText.convert(
        '${JsonReader.string(json['description'])}\n'
        '${JsonReader.string(json['requirements'])}',
      ),
      tags: [
        JsonReader.string(json['department']),
      ].where((element) => element.isNotEmpty).toList(),
      isRemote: json['remote'] == true,
    );
  }
}
