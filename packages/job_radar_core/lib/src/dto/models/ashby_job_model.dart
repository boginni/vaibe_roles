import '../entities/job_entity.dart';
import '../enums/job_source_enum.dart';
import '../../utils/html_to_text.dart';
import '../../utils/json_reader.dart';

class AshbyJobModel extends JobEntity {
  const AshbyJobModel({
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

  factory AshbyJobModel.fromJson(
    Map<String, dynamic> json, {
    required String companyName,
  }) {
    final plain = JsonReader.string(json['descriptionPlain']);

    return AshbyJobModel(
      id: '${JobSourceEnum.companyBoards.name}:ashby:${JsonReader.string(json['id'])}',
      source: JobSourceEnum.companyBoards,
      title: JsonReader.string(json['title']),
      company: companyName,
      location: JsonReader.string(json['location']),
      url: JsonReader.string(json['jobUrl']),
      publishedAt: JsonReader.isoDate(json['publishedAt']),
      description: plain.isNotEmpty
          ? plain
          : HtmlToText.convert(JsonReader.string(json['descriptionHtml'])),
      tags: [
        JsonReader.string(json['department']),
        JsonReader.string(json['employmentType']),
      ].where((element) => element.isNotEmpty).toList(),
      isRemote: json['isRemote'] == true,
    );
  }
}
