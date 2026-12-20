import '../entities/job_entity.dart';
import '../enums/job_source_enum.dart';
import '../../utils/html_to_text.dart';
import '../../utils/json_reader.dart';

class GreenhouseJobModel extends JobEntity {
  const GreenhouseJobModel({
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

  factory GreenhouseJobModel.fromJson(
    Map<String, dynamic> json, {
    required String companyName,
  }) {
    final location = json['location'] is Map<String, dynamic>
        ? JsonReader.string((json['location'] as Map<String, dynamic>)['name'])
        : '';

    return GreenhouseJobModel(
      id: '${JobSourceEnum.companyBoards.name}:greenhouse:${JsonReader.string(json['id'])}',
      source: JobSourceEnum.companyBoards,
      title: JsonReader.string(json['title']),
      company: companyName,
      location: location,
      url: JsonReader.string(json['absolute_url']),
      publishedAt: JsonReader.isoDate(json['updated_at']),
      description: HtmlToText.convert(JsonReader.string(json['content'])),
      isRemote:
          location.toLowerCase().contains('remot') ||
          location.toLowerCase().contains('teletrabalho'),
    );
  }
}
