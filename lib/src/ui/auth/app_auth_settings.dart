import 'package:feature_auth/feature_auth.dart';

import 'app_auth_navigator.dart';
import 'app_auth_texts.dart';

class AppAuthSettings {
  const AppAuthSettings({
    this.view = const AuthViewSettings(
      textsOf: getAppAuthTexts,
      navigator: AppAuthNavigator(),
    ),
    this.destinationSettings = const AuthDestinationSettings(),
  });

  final AuthViewSettings view;

  final AuthDestinationSettings destinationSettings;
}
