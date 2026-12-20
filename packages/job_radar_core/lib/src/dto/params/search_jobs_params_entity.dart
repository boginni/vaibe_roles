class SearchJobsParamsEntity {
  final List<String> keywords;

  const SearchJobsParamsEntity({
    this.keywords = const ['flutter', 'dart'],
  });

  String get primaryKeyword => keywords.isEmpty ? 'flutter' : keywords.first;
}
