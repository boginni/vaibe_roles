import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/search_strategy_entity.dart';

class StrategiesStore extends ChangeNotifier
    implements ValueListenable<StrategiesStoreState> {
  StrategiesStoreState _state = StrategiesStoreState.initial();

  StrategiesStoreState get state => _state;

  set state(StrategiesStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  StrategiesStoreState get value => _state;
}

sealed class StrategiesStoreState {
  const StrategiesStoreState();

  factory StrategiesStoreState.initial() = StrategiesStoreInitialState;

  factory StrategiesStoreState.loading() = StrategiesStoreLoadingState;

  factory StrategiesStoreState.failure(Failure failure) =
      StrategiesStoreFailureState;

  factory StrategiesStoreState.success(
    List<SearchStrategyEntity> strategies, {
    required String keyword,
  }) = StrategiesStoreSuccessState;
}

class StrategiesStoreInitialState extends StrategiesStoreState {
  const StrategiesStoreInitialState();
}

class StrategiesStoreLoadingState extends StrategiesStoreState {
  const StrategiesStoreLoadingState();
}

class StrategiesStoreFailureState extends StrategiesStoreState {
  const StrategiesStoreFailureState(this.failure);

  final Failure failure;
}

class StrategiesStoreSuccessState extends StrategiesStoreState {
  const StrategiesStoreSuccessState(
    this.strategies, {
    required this.keyword,
  });

  final List<SearchStrategyEntity> strategies;
  final String keyword;
}
