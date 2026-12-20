import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/search_strategy_entity.dart';
import '../../../domain/dto/enums/search_strategy_category_enum.dart';
import '../../app/extensions/context_extensions.dart';
import 'strategy_category_section_widget.dart';

class StrategiesSuccessComponent extends StatelessWidget {
  const StrategiesSuccessComponent({
    super.key,
    required this.strategies,
    required this.keyword,
    required this.onTapStrategy,
  });

  final List<SearchStrategyEntity> strategies;
  final String keyword;
  final ValueChanged<SearchStrategyEntity> onTapStrategy;

  @override
  Widget build(BuildContext context) {
    final usedCategories = SearchStrategyCategoryEnum.values.where(
      (category) => strategies.any((strategy) => strategy.category == category),
    );

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(
            context.l10n.strategies_intro_x(keyword),
            style: context.textTheme.bodyMedium,
          ),
        ),

        for (final category in usedCategories)
          StrategyCategorySectionWidget(
            category: category,
            strategies: strategies
                .where((strategy) => strategy.category == category)
                .toList(),
            onTapStrategy: onTapStrategy,
          ),
      ],
    );
  }
}
