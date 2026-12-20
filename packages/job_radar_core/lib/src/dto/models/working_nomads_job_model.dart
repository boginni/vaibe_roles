import '../entities/job_entity.dart';
import '../enums/job_source_enum.dart';
import '../../utils/html_to_text.dart';
import '../../utils/json_reader.dart';

class WorkingNomadsJobModel extends JobEntity {
  const WorkingNomadsJobModel({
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

  factory WorkingNomadsJobModel.fromJson(Map<String, dynamic> json) {
    final url = JsonReader.string(json['url']);

    return WorkingNomadsJobModel(
      id: '${JobSourceEnum.workingNomads.name}:$url',
      source: JobSourceEnum.workingNomads,
      title: JsonReader.string(json['title']),
      company: JsonReader.string(json['company_name']),
      location: JsonReader.string(json['location']),
      url: url,
      publishedAt: JsonReader.isoDate(json['pub_date']),
      description: HtmlToText.convert(JsonReader.string(json['description'])),
      tags: JsonReader.stringList(json['tags']),
      isRemote: true,
    );
  }
}
