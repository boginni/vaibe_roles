import 'package:xml/xml.dart';

import '../entities/job_entity.dart';
import '../enums/job_source_enum.dart';
import '../../utils/html_to_text.dart';
import '../../utils/rfc822_date.dart';

class WeWorkRemotelyJobModel extends JobEntity {
  const WeWorkRemotelyJobModel({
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

  factory WeWorkRemotelyJobModel.fromXml(XmlElement itemElement) {
    String read(String name) =>
        itemElement.getElement(name)?.innerText.trim() ?? '';

    final rawTitle = read('title');
    final separator = rawTitle.indexOf(':');
    final hasCompany = separator > 0;
    final link = read('link');

    return WeWorkRemotelyJobModel(
      id: '${JobSourceEnum.weWorkRemotely.name}:${read('guid').isEmpty ? link : read('guid')}',
      source: JobSourceEnum.weWorkRemotely,
      title: hasCompany ? rawTitle.substring(separator + 1).trim() : rawTitle,
      company: hasCompany ? rawTitle.substring(0, separator).trim() : '',
      location: read('region'),
      url: link,
      publishedAt: Rfc822Date.tryParse(read('pubDate')),
      description: HtmlToText.convert(read('description')),
      tags: [
        read('category'),
        read('type'),
      ].where((element) => element.isNotEmpty).toList(),
      isRemote: true,
    );
  }
}
