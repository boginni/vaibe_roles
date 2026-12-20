import '../entities/job_entity.dart';
import '../enums/job_source_enum.dart';
import '../../utils/html_to_text.dart';
import '../../utils/json_reader.dart';

class LeverJobModel extends JobEntity {
  const LeverJobModel({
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

  factory LeverJobModel.fromJson(
    Map<String, dynamic> json, {
    required String companyName,
  }) {
    final categories = json['categories'] is Map<String, dynamic>
        ? json['categories'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final lists = json['lists'] is List ? json['lists'] as List : const [];
    final listsText = lists
        .whereType<Map<String, dynamic>>()
        .map(
          (e) =>
              '${JsonReader.string(e['text'])}\n'
              '${HtmlToText.convert(JsonReader.string(e['content']))}',
        )
        .join('\n\n');

    return LeverJobModel(
      id: '${JobSourceEnum.companyBoards.name}:lever:${JsonReader.string(json['id'])}',
      source: JobSourceEnum.companyBoards,
      title: JsonReader.string(json['text']),
      company: companyName,
      location: JsonReader.string(categories['location']),
      url: JsonReader.string(json['hostedUrl']),
      publishedAt: JsonReader.epochMilliseconds(json['createdAt']),
      description: [
        JsonReader.string(json['descriptionPlain']),
        listsText,
        JsonReader.string(json['additionalPlain']),
      ].where((element) => element.isNotEmpty).join('\n\n'),
      tags: [
        JsonReader.string(categories['commitment']),
        JsonReader.string(categories['team']),
      ].where((element) => element.isNotEmpty).toList(),
      isRemote: JsonReader.string(json['workplaceType']) == 'remote',
    );
  }
}
