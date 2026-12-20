import '../entities/job_entity.dart';
import '../enums/job_source_enum.dart';
import '../../utils/html_to_text.dart';
import '../../utils/json_reader.dart';

class JobdataJobModel extends JobEntity {
  const JobdataJobModel({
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

  factory JobdataJobModel.fromJson(Map<String, dynamic> json) {
    final company = json['company'] is Map<String, dynamic>
        ? json['company'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final types = json['types'] is List ? json['types'] as List : const [];

    return JobdataJobModel(
      id: '${JobSourceEnum.jobdata.name}:${JsonReader.string(json['id'])}',
      source: JobSourceEnum.jobdata,
      title: JsonReader.string(json['title']),
      company: JsonReader.string(company['name']),
      location: JsonReader.string(json['location']),
      url: JsonReader.string(json['application_url']),
      publishedAt: JsonReader.isoDate(json['published']),
      description: HtmlToText.convert(JsonReader.string(json['description'])),
      tags: types
          .whereType<Map<String, dynamic>>()
          .map((e) => JsonReader.string(e['name']))
          .where((element) => element.isNotEmpty)
          .toList(),
      isRemote: json['has_remote'] == true,
      logoUrl: JsonReader.nullableString(company['logo']),
      salary: JsonReader.salaryRange(
        json['salary_min'],
        json['salary_max'],
        currency: JsonReader.nullableString(json['salary_currency']),
      ),
    );
  }
}
