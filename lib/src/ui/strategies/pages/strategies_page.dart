import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/search_strategy_entity.dart';
import '../components/strategies_success_component.dart';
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
              StrategiesSuccessComponent(
                strategies: strategies,
                keyword: keyword,
                onTapStrategy: onTapStrategy,
              ),
          };
        },
      ),
    );
  }
}
