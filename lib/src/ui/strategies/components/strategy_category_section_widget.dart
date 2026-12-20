import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/search_strategy_entity.dart';
import '../../../domain/dto/enums/search_strategy_category_enum.dart';
import 'strategy_category_header_widget.dart';
import 'strategy_tile_widget.dart';

class StrategyCategorySectionWidget extends StatelessWidget {
  const StrategyCategorySectionWidget({
    super.key,
    required this.category,
    required this.strategies,
    required this.onTapStrategy,
  });

  final SearchStrategyCategoryEnum category;
  final List<SearchStrategyEntity> strategies;
  final ValueChanged<SearchStrategyEntity> onTapStrategy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = switch (category) {
      SearchStrategyCategoryEnum.bigBoards => l10n.big_job_boards,
      SearchStrategyCategoryEnum.brazil => l10n.brazilian_job_boards,
      SearchStrategyCategoryEnum.remoteAndInternational =>
        l10n.remote_and_international_boards,
      SearchStrategyCategoryEnum.talentMarketplaces => l10n.talent_marketplaces,
      SearchStrategyCategoryEnum.communitiesAndSocial =>
        l10n.communities_and_social_posts,
      SearchStrategyCategoryEnum.companyCareerPages =>
        l10n.company_career_pages,
    };

    final tip = switch (category) {
      SearchStrategyCategoryEnum.bigBoards => l10n.big_job_boards_tip,
      SearchStrategyCategoryEnum.brazil => l10n.brazilian_job_boards_tip,
      SearchStrategyCategoryEnum.remoteAndInternational =>
        l10n.remote_and_international_boards_tip,
      SearchStrategyCategoryEnum.talentMarketplaces =>
        l10n.talent_marketplaces_tip,
      SearchStrategyCategoryEnum.communitiesAndSocial =>
        l10n.communities_and_social_posts_tip,
      SearchStrategyCategoryEnum.companyCareerPages =>
        l10n.company_career_pages_tip,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StrategyCategoryHeaderWidget(title: title, tip: tip),

        for (final strategy in strategies)
          StrategyTileWidget(
            strategy: strategy,
            onTap: () => onTapStrategy(strategy),
          ),
      ],
    );
  }
}
