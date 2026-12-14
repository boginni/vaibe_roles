import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/material.dart';

extension AppearanceSettingsExtension on Settings {
  ThemeMode get themeMode => switch (get(AppearanceSettings.themeMode)) {
    ThemeModeEnum.system => ThemeMode.system,
    ThemeModeEnum.light => ThemeMode.light,
    ThemeModeEnum.dark => ThemeMode.dark,
  };

  Locale? get locale => switch (get(AppearanceSettings.language)) {
    final String language => Locale(language),
    null => null,
  };
}
