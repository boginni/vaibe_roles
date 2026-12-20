import 'package:dio/dio.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:feature_auth_firebase/feature_auth_firebase.dart';
import 'package:get_it/get_it.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';
import 'package:job_radar_core/job_radar_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/environment_settings.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/candidate_profile_repository.dart';
import '../../domain/repositories/device_runtime_repository.dart';
import '../../domain/repositories/job_tracking_repository.dart';
import '../../domain/repositories/jobs_repository.dart';
import '../../domain/repositories/radar_repository.dart';
import '../../domain/repositories/search_strategies_repository.dart';
import '../../external/datasources/cloud_jobs_datasource.dart';
import '../../external/datasources/cloud_profile_datasource.dart';
import '../../external/datasources/cloud_tracking_datasource.dart';
import '../../external/datasources/device_runtime_datasource.dart';
import '../../external/datasources/migrating_auth_session_datasource.dart';
import '../../external/datasources/search_strategies_datasource.dart';
import '../../external/repositories/auth_repository_impl.dart';
import '../../external/repositories/candidate_profile_repository_impl.dart';
import '../../external/repositories/device_runtime_repository_impl.dart';
import '../../external/repositories/job_tracking_repository_impl.dart';
import '../../external/repositories/jobs_repository_impl.dart';
import '../../external/repositories/radar_repository_impl.dart';
import '../../external/repositories/search_strategies_repository_impl.dart';

class AppDependencies {
  static final GetIt _app = GetIt.asNewInstance();

  static void init() {
    _registerAll(_app);
  }

  static void _registerAll(GetIt locator) {
    const environment = EnvironmentSettings();

    final preferences = SharedPreferencesAsync();

    final settings = Settings(
      JsonTextSettingsDatasource(
        readText: () => preferences.getString('settings'),
        writeText: (text) => preferences.setString('settings', text),
      ),
      plugins: const [AppearanceSettings()],
    );

    locator.registerSingleton(settings);

    locator.registerFactory(() => const DeviceRuntimeDatasource());

    locator.registerFactory<DeviceRuntimeRepository>(
      () => DeviceRuntimeRepositoryImpl(locator.get()),
    );

    final auth = createFirebaseAuthAdapter(
      Dio(),
      MigratingAuthSessionDatasource(
        preferences,
        PreferencesAuthSessionDatasource(preferences),
      ),
      settings: FirebaseAuthSettingsEntity(
        apiKey: environment.firebaseApiKey,
        emulatorHost: environment.authEmulatorHost,
      ),
      languageCode: () => settings.get(AppearanceSettings.language) ?? '',
    );

    locator.registerSingleton(auth);

    locator.registerSingleton(
      FirestoreClient(
        Dio(),
        projectId: environment.firebaseProjectId,
        emulatorHost: environment.firestoreEmulatorHost,
        tokenProvider: () => _accessToken(auth.session),
      ),
    );

    locator.registerFactory<AuthRepository>(
      () => AuthRepositoryImpl(auth.session),
    );

    locator.registerFactory(() => CloudJobsDatasource(locator.get()));

    locator.registerFactory<RadarRepository>(
      () => RadarRepositoryImpl(locator.get(), locator.get()),
    );

    locator.registerFactory<JobsRepository>(
      () => JobsRepositoryImpl(const JobSearchService([]), locator.get()),
    );

    locator.registerFactory(() => CloudTrackingDatasource(locator.get()));

    locator.registerFactory<JobTrackingRepository>(
      () => JobTrackingRepositoryImpl(locator.get(), locator.get()),
    );

    locator.registerFactory(() => CloudProfileDatasource(locator.get()));

    locator.registerFactory<CandidateProfileRepository>(
      () => CandidateProfileRepositoryImpl(locator.get(), locator.get()),
    );

    locator.registerFactory(() => const SearchStrategiesDatasource());

    locator.registerFactory<SearchStrategiesRepository>(
      () => SearchStrategiesRepositoryImpl(locator.get()),
    );
  }

  static Future<String?> _accessToken(AuthSessionRepository session) async {
    final result = await session.accessToken();

    if (result.isFailure) {
      result.failure.throwError();
    }

    return result.success;
  }

  static void restart() {
    _app.reset();
  }

  static T get<T extends Object>({
    dynamic param1,
    dynamic param2,
    String? instanceName,
    Type? type,
  }) => _app.get();

  static void registerSingleton<T extends Object>(T instance) {
    _app.registerSingleton(instance);
  }
}
