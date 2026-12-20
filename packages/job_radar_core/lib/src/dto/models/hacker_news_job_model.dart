import '../entities/job_entity.dart';
import '../enums/job_source_enum.dart';
import '../../utils/html_to_text.dart';
import '../../utils/json_reader.dart';

class HackerNewsJobModel extends JobEntity {
  const HackerNewsJobModel({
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

  factory HackerNewsJobModel.fromJson(Map<String, dynamic> json) {
    final id = JsonReader.string(json['objectID']);
    final text = HtmlToText.convert(JsonReader.string(json['comment_text']));
    final firstLine = text.split('\n').first.trim();
    final segments = firstLine
        .split('|')
        .map((e) => e.trim())
        .where((element) => element.isNotEmpty)
        .toList();

    return HackerNewsJobModel(
      id: '${JobSourceEnum.hackerNews.name}:$id',
      source: JobSourceEnum.hackerNews,
      title: segments.length > 1 ? segments.skip(1).join(' | ') : firstLine,
      company: segments.isEmpty ? '' : segments.first,
      location: '',
      url: 'https://news.ycombinator.com/item?id=$id',
      publishedAt: JsonReader.isoDate(json['created_at']),
      description: text,
      isRemote: firstLine.toLowerCase().contains('remote'),
    );
  }
}
