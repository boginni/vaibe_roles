import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/search_strategy_entity.dart';
import '../../../domain/environment_settings.dart';

class StrategyTileWidget extends StatelessWidget {
  const StrategyTileWidget({
    super.key,
    required this.strategy,
    required this.onTap,
  });

  final SearchStrategyEntity strategy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: FaviconImage(
        url: strategy.iconUrl,
        size: 28,
        proxyUrl: const EnvironmentSettings().faviconProxy,
      ),
      title: Text(strategy.name),
      subtitle: Text(
        Uri.tryParse(strategy.url)?.host ?? strategy.url,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.open_in_new, size: 18),
      onTap: onTap,
    );
  }
}
