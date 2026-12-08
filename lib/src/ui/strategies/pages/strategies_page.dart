import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/search_strategy_entity.dart';
import '../../../domain/dto/enums/search_strategy_category_enum.dart';
import '../../../domain/environment.dart';
import '../../app/extensions/context_extensions.dart';
import '../components/strategy_category_header_widget.dart';
import '../controllers/strategies_controller.dart';
import '../controllers/strategies_store.dart';

class StrategiesPage extends StatefulWidget {
  const StrategiesPage({
    super.key,
    required this.controller,
  });

  final StrategiesController controller;

  @override
  State<StrategiesPage> createState() => _StrategiesPageState();
}

class _StrategiesPageState extends State<StrategiesPage> {
  StrategiesController get controller => widget.controller;

  StrategiesStore get store => controller.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (store.state is StrategiesStoreInitialState) {
        controller.load();
      }
    });
  }

  Future<void> onTapStrategy(SearchStrategyEntity strategy) async {
    final result = await controller.openStrategy(strategy);

    if (result.isFailure) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.could_not_open_the_link)),
        );
      }

      result.failure.throwError();
    }
  }

  (String, String) categoryTexts(SearchStrategyCategoryEnum category) {
    final l10n = context.l10n;

    return switch (category) {
      SearchStrategyCategoryEnum.bigBoards => (
        l10n.big_job_boards,
        l10n.big_job_boards_tip,
      ),
      SearchStrategyCategoryEnum.brazil => (
        l10n.brazilian_job_boards,
        l10n.brazilian_job_boards_tip,
      ),
      SearchStrategyCategoryEnum.remoteAndInternational => (
        l10n.remote_and_international_boards,
        l10n.remote_and_international_boards_tip,
      ),
      SearchStrategyCategoryEnum.talentMarketplaces => (
        l10n.talent_marketplaces,
        l10n.talent_marketplaces_tip,
      ),
      SearchStrategyCategoryEnum.communitiesAndSocial => (
        l10n.communities_and_social_posts,
        l10n.communities_and_social_posts_tip,
      ),
      SearchStrategyCategoryEnum.companyCareerPages => (
        l10n.company_career_pages,
        l10n.company_career_pages_tip,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.strategies),
      ),
      body: ValueListenableBuilder(
        valueListenable: store,
        builder: (context, state, child) {
          return switch (state) {
            StrategiesStoreInitialState() => const SizedBox.shrink(),
            StrategiesStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            StrategiesStoreFailureState() => Center(
              child: FilledButton.tonal(
                onPressed: controller.load,
                child: Text(context.l10n.try_again),
              ),
            ),
            StrategiesStoreSuccessState(:final strategies, :final keyword) =>
              _buildSuccess(strategies, keyword),
          };
        },
      ),
    );
  }

  Widget _buildSuccess(List<SearchStrategyEntity> strategies, String keyword) {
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
        for (final category in SearchStrategyCategoryEnum.values) ...[
          if (strategies.any((e) => e.category == category)) ...[
            StrategyCategoryHeaderWidget(
              title: categoryTexts(category).$1,
              tip: categoryTexts(category).$2,
            ),
            for (final strategy in strategies.where(
              (e) => e.category == category,
            ))
              ListTile(
                leading: FaviconImage(
                  url: strategy.iconUrl,
                  size: 28,
                  proxyUrl: Environment.faviconProxy,
                ),
                title: Text(strategy.name),
                subtitle: Text(
                  Uri.tryParse(strategy.url)?.host ?? strategy.url,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.open_in_new, size: 18),
                onTap: () => onTapStrategy(strategy),
              ),
          ],
        ],
      ],
    );
  }
}
