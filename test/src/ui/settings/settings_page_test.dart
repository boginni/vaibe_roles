import 'package:app_template/src/domain/dto/entities/user_entity.dart';
import 'package:app_template/src/domain/repositories/auth_repository.dart';
import 'package:app_template/src/ui/settings/controllers/settings_controller.dart';
import 'package:app_template/src/ui/settings/controllers/settings_store.dart';
import 'package:app_template/src/ui/settings/pages/settings_page.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../material_app_testing.dart';

class FakeAuthRepository extends Fake implements AuthRepository {
  bool isSignedOut = false;

  @override
  Future<Result<UserEntity?>> currentUser() async =>
      const Result.success(UserEntity(uid: 'guest', email: ''));

  @override
  Future<Result<void>> signOut() async {
    isSignedOut = true;

    return const Result.success();
  }
}

void main() {
  testWidgets(
    'given a guest '
    'when choosing the dark theme and trying to sign out '
    'then the theme is set and they are warned before losing their data',
    (tester) async {
      final auth = FakeAuthRepository();
      final settings = Settings(
        InMemorySettingsDatasource(),
        plugins: const [AppearanceSettings()],
      );

      await tester.pumpWidget(
        MaterialAppTesting(
          builder: (context) => SettingsPage(
            controller: SettingsController(
              settings,
              auth,
              store: SettingsStore(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Application profile'), findsOneWidget);
      expect(find.text('Create account'), findsOneWidget);

      await tester.ensureVisible(find.text('Sign out'));
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      expect(find.textContaining('guest account'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(auth.isSignedOut, isFalse);

      await tester.ensureVisible(find.text('System'));
      await tester.tap(find.text('System'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark').last);
      await tester.pumpAndSettle();
      expect(settings.get(AppearanceSettings.themeMode), ThemeModeEnum.dark);
    },
  );
}
