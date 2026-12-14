import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/user_entity.dart';

class SettingsStore extends ChangeNotifier
    implements ValueListenable<SettingsStore> {
  SettingsStore();

  String? _selectedSection;
  UserEntity? _user;

  String? get selectedSection => _selectedSection;

  UserEntity? get user => _user;

  @override
  SettingsStore get value => this;

  set selectedSection(String? value) {
    _selectedSection = value;
    notifyListeners();
  }

  set user(UserEntity? value) {
    _user = value;
    notifyListeners();
  }
}
