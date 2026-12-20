import '../entities/job_entity.dart';
import '../enums/job_source_enum.dart';
import '../../utils/html_to_text.dart';
import '../../utils/json_reader.dart';

class HimalayasJobModel extends JobEntity {
  const HimalayasJobModel({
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

  factory HimalayasJobModel.fromJson(Map<String, dynamic> json) {
    final restrictions = JsonReader.stringList(json['locationRestrictions']);

    return HimalayasJobModel(
      id: '${JobSourceEnum.himalayas.name}:${JsonReader.string(json['guid'])}',
      source: JobSourceEnum.himalayas,
      title: JsonReader.string(json['title']),
      company: JsonReader.string(json['companyName']),
      location: restrictions.length > 3
          ? '${restrictions.take(3).join(', ')} +${restrictions.length - 3}'
          : restrictions.join(', '),
      url: JsonReader.string(json['applicationLink']),
      publishedAt: JsonReader.epochSeconds(json['pubDate']),
      description: HtmlToText.convert(JsonReader.string(json['description'])),
      tags: [
        ...JsonReader.stringList(json['seniority']),
        ...JsonReader.stringList(json['categories']),
      ],
      isRemote: true,
      logoUrl: JsonReader.nullableString(json['companyLogo']),
      salary: JsonReader.salaryRange(
        json['minSalary'],
        json['maxSalary'],
        currency: JsonReader.nullableString(json['currency']),
      ),
    );
  }
}
