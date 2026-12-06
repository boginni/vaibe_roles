import '../enums/search_strategy_category_enum.dart';

class SearchStrategyEntity {
  final String name;
  final SearchStrategyCategoryEnum category;
  final String url;
  final String iconUrl;

  const SearchStrategyEntity({
    required this.name,
    required this.category,
    required this.url,
    String? iconUrl,
  }) : iconUrl = iconUrl ?? url;
}
