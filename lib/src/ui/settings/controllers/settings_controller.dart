import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_settings/feature_settings.dart';

import '../../../domain/repositories/auth_repository.dart';
import 'settings_store.dart';

class SettingsController {
  final Settings settings;
  final AuthRepository authRepository;
  final SettingsStore store;

  const SettingsController(
    this.settings,
    this.authRepository, {
    required this.store,
  });

  Future<void> load() async {
    final result = await authRepository.currentUser();

    if (result.isFailure) {
      result.failure.throwError();
    }

    store.user = result.success;
  }

  Future<Result<void>> signOut() => authRepository.signOut();

  void selectSection(String section) {
    store.selectedSection = section;
  }

  void setThemeMode(ThemeModeEnum themeMode) =>
      settings.set(AppearanceSettings.themeMode, themeMode);

  void setLanguage(String? language) =>
      settings.set(AppearanceSettings.language, language);
}
