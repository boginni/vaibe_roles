import 'package:flutter/foundation.dart';

import 'shell_tab_enum.dart';

class ShellStore extends ChangeNotifier implements ValueListenable<ShellStore> {
  ShellStore({ShellTabEnum initialTab = ShellTabEnum.jobs}) : _tab = initialTab;

  ShellTabEnum _tab;

  ShellTabEnum get tab => _tab;

  set tab(ShellTabEnum value) {
    _tab = value;
    notifyListeners();
  }

  @override
  ShellStore get value => this;
}
