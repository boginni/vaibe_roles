import '../entities/job_entity.dart';
import '../enums/job_source_enum.dart';
import '../../utils/html_to_text.dart';
import '../../utils/json_reader.dart';

class RemotiveJobModel extends JobEntity {
  const RemotiveJobModel({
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

  factory RemotiveJobModel.fromJson(Map<String, dynamic> json) {
    return RemotiveJobModel(
      id: '${JobSourceEnum.remotive.name}:${JsonReader.string(json['id'])}',
      source: JobSourceEnum.remotive,
      title: JsonReader.string(json['title']),
      company: JsonReader.string(json['company_name']),
      location: JsonReader.string(json['candidate_required_location']),
      url: JsonReader.string(json['url']),
      publishedAt: JsonReader.isoDate(
        json['publication_date'],
        shouldAssumeUtc: true,
      ),
      description: HtmlToText.convert(JsonReader.string(json['description'])),
      tags: JsonReader.stringList(json['tags']),
      isRemote: true,
      salary: JsonReader.nullableString(json['salary']),
      logoUrl:
          JsonReader.nullableString(json['company_logo_url']) ??
          JsonReader.nullableString(json['company_logo']),
    );
  }
}
