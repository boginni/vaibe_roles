import '../entities/job_entity.dart';
import '../enums/job_source_enum.dart';
import '../../utils/html_to_text.dart';
import '../../utils/json_reader.dart';

class RemoteOkJobModel extends JobEntity {
  const RemoteOkJobModel({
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

  factory RemoteOkJobModel.fromJson(Map<String, dynamic> json) {
    return RemoteOkJobModel(
      id: '${JobSourceEnum.remoteOk.name}:${JsonReader.string(json['id'])}',
      source: JobSourceEnum.remoteOk,
      title: JsonReader.string(json['position']),
      company: JsonReader.string(json['company']),
      location: JsonReader.string(json['location']),
      url: JsonReader.string(json['url']),
      publishedAt: JsonReader.isoDate(json['date']),
      description: HtmlToText.convert(JsonReader.string(json['description'])),
      tags: JsonReader.stringList(json['tags']),
      isRemote: true,
      logoUrl:
          JsonReader.nullableString(json['company_logo']) ??
          JsonReader.nullableString(json['logo']),
      salary: JsonReader.salaryRange(
        json['salary_min'],
        json['salary_max'],
        currency: 'USD',
      ),
    );
  }
}
