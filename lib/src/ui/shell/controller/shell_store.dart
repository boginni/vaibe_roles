import 'package:flutter/foundation.dart';

enum ShellTabEnum {
  jobs,
  tracked,
  strategies,
}

class ShellStore extends ChangeNotifier
    implements ValueListenable<ShellStoreState> {
  ShellStore({ShellTabEnum initialTab = ShellTabEnum.jobs})
    : _state = ShellStoreState.ready(initialTab);

  ShellStoreState _state;

  ShellStoreState get state => _state;

  set state(ShellStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  ShellStoreState get value => _state;
}

sealed class ShellStoreState {
  const ShellStoreState();

  factory ShellStoreState.ready(ShellTabEnum tab) = ShellStoreReadyState;
}

class ShellStoreReadyState extends ShellStoreState {
  const ShellStoreReadyState(this.tab);

  final ShellTabEnum tab;
}
