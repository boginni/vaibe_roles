import '../entities/job_entity.dart';
import '../enums/job_source_enum.dart';
import '../../utils/html_to_text.dart';
import '../../utils/json_reader.dart';

class GetOnBoardJobModel extends JobEntity {
  const GetOnBoardJobModel({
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

  factory GetOnBoardJobModel.fromJson(Map<String, dynamic> json) {
    final attributes = json['attributes'] is Map<String, dynamic>
        ? json['attributes'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final links = json['links'] is Map<String, dynamic>
        ? json['links'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final company = _readObjectAt(attributes, ['company', 'data']);
    final companyName = JsonReader.string(
      _readObjectAt(company, ['attributes'])['name'],
    );

    return GetOnBoardJobModel(
      id: '${JobSourceEnum.getOnBoard.name}:${JsonReader.string(json['id'])}',
      source: JobSourceEnum.getOnBoard,
      title: JsonReader.string(attributes['title']),
      company: companyName.isNotEmpty
          ? companyName
          : JsonReader.string(company['id']),
      location: JsonReader.stringList(attributes['countries']).join(', '),
      url: JsonReader.string(links['public_url']),
      publishedAt: JsonReader.epochSeconds(attributes['published_at']),
      description: HtmlToText.convert(
        [
          attributes['description'],
          attributes['functions'],
          attributes['desirable'],
        ].map(JsonReader.string).join('\n'),
      ),
      tags: [
        JsonReader.string(attributes['category_name']),
      ].where((element) => element.isNotEmpty).toList(),
      isRemote: attributes['remote'] == true,
      logoUrl: JsonReader.nullableString(
        _readObjectAt(company, ['attributes'])['logo'],
      ),
      salary: JsonReader.salaryRange(
        attributes['min_salary'],
        attributes['max_salary'],
        currency: 'USD',
      ),
    );
  }

  static Map<String, dynamic> _readObjectAt(
    Map<String, dynamic> json,
    List<String> path,
  ) {
    Object? jsonObject = json;

    for (final fieldName in path) {
      if (jsonObject is! Map<String, dynamic>) {
        return const {};
      }

      jsonObject = jsonObject[fieldName];
    }

    return jsonObject is Map<String, dynamic> ? jsonObject : const {};
  }
}
