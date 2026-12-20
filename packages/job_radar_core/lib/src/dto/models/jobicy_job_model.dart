import '../entities/job_entity.dart';
import '../enums/job_source_enum.dart';
import '../../utils/html_to_text.dart';
import '../../utils/json_reader.dart';

class JobicyJobModel extends JobEntity {
  const JobicyJobModel({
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

  factory JobicyJobModel.fromJson(Map<String, dynamic> json) {
    return JobicyJobModel(
      id: '${JobSourceEnum.jobicy.name}:${JsonReader.string(json['id'])}',
      source: JobSourceEnum.jobicy,
      title: HtmlToText.decodeEntities(JsonReader.string(json['jobTitle'])),
      company: JsonReader.string(json['companyName']),
      location: JsonReader.string(json['jobGeo']),
      url: JsonReader.string(json['url']),
      publishedAt: JsonReader.isoDate(json['pubDate'], shouldAssumeUtc: true),
      description: HtmlToText.convert(
        JsonReader.string(json['jobDescription']),
      ),
      tags: [
        JsonReader.string(json['jobLevel']),
        ...JsonReader.stringList(json['jobIndustry']),
      ].where((element) => element.isNotEmpty).toList(),
      isRemote: true,
      logoUrl: JsonReader.nullableString(json['companyLogo']),
      salary: JsonReader.salaryRange(
        json['salaryMin'],
        json['salaryMax'],
        currency: JsonReader.nullableString(json['salaryCurrency']),
      ),
    );
  }
}
