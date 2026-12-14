import 'package:app_l10n/app_l10n.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

class AppearanceSettingsComponent extends StatelessWidget {
  const AppearanceSettingsComponent({
    super.key,
    required this.themeMode,
    required this.language,
    required this.onThemeModeChanged,
    required this.onLanguageChanged,
  });

  final ThemeModeEnum themeMode;
  final String? language;
  final ValueChanged<ThemeModeEnum> onThemeModeChanged;
  final ValueChanged<String?> onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SettingsGroupComponent(
      children: [
        ChoiceSettingTile<ThemeModeEnum>(
          title: l10n.theme,
          value: themeMode,
          style: ChoiceStyleEnum.menu,
          onChanged: onThemeModeChanged,
          options: [
            SettingOptionEntity(
              value: ThemeModeEnum.system,
              label: l10n.system_theme,
            ),
            SettingOptionEntity(
              value: ThemeModeEnum.light,
              label: l10n.light_theme,
            ),
            SettingOptionEntity(
              value: ThemeModeEnum.dark,
              label: l10n.dark_theme,
            ),
          ],
        ),
        ChoiceSettingTile<String?>(
          title: l10n.language,
          value: language,
          style: ChoiceStyleEnum.menu,
          onChanged: onLanguageChanged,
          options: [
            SettingOptionEntity(value: null, label: l10n.system_language),
            const SettingOptionEntity(value: 'en', label: 'English'),
            const SettingOptionEntity(value: 'pt', label: 'Português'),
          ],
        ),
      ],
    );
  }
}
