import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';
import 'package:job_radar_core/job_radar_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/environment.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/device_runtime_repository.dart';
import '../../domain/repositories/job_tracking_repository.dart';
import '../../domain/repositories/jobs_repository.dart';
import '../../domain/repositories/radar_repository.dart';
import '../../domain/repositories/search_strategies_repository.dart';
import '../../external/datasources/auth_session_datasource.dart';
import '../../external/datasources/cloud_jobs_datasource.dart';
import '../../external/datasources/cloud_tracking_datasource.dart';
import '../../external/datasources/device_runtime_datasource.dart';
import '../../external/datasources/job_tracking_datasource.dart';
import '../../external/datasources/search_strategies_datasource.dart';
import '../../external/repositories/auth_repository_impl.dart';
import '../../external/repositories/device_runtime_repository_impl.dart';
import '../../external/repositories/job_tracking_repository_impl.dart';
import '../../external/repositories/jobs_repository_impl.dart';
import '../../external/repositories/radar_repository_impl.dart';
import '../../external/repositories/search_strategies_repository_impl.dart';
import 'controllers/app_store.dart';

class AppDependencies {
  static final GetIt _app = GetIt.asNewInstance();

  static void init() {
    _init(_app);
  }

  static void _init(GetIt i) {
    final dio = createJobRadarDio();

    i.registerSingleton(dio);
    i.registerSingleton(AppStore());

    // --

    i.registerFactory(() => const DeviceRuntimeDatasource());

    i.registerFactory<DeviceRuntimeRepository>(
      () => DeviceRuntimeRepositoryImpl(i.get()),
    );

    // --

    final auth = AuthSessionDatasource(
      Environment.isCloudConfigured
          ? FirebaseAuthClient(
              Dio(),
              apiKey: Environment.firebaseApiKey,
              emulatorHost: Environment.authEmulatorHost,
            )
          : null,
      SharedPreferencesAsync(),
    );

    i.registerSingleton(auth);

    i.registerSingleton(
      FirestoreClient(
        Dio(),
        projectId: Environment.firebaseProjectId,
        emulatorHost: Environment.firestoreEmulatorHost,
        tokenProvider: auth.idToken,
      ),
    );

    i.registerFactory<AuthRepository>(() => AuthRepositoryImpl(i.get()));

    // --

    i.registerFactory(() => CloudJobsDatasource(i.get()));

    i.registerFactory<RadarRepository>(
      () => RadarRepositoryImpl(i.get(), i.get()),
    );

    i.registerFactory<JobsRepository>(
      () => JobsRepositoryImpl(
        JobSearchService(
          createDefaultJobSources(dio, githubToken: Environment.githubToken),
        ),
        i.get(),
        i.get(),
      ),
    );

    // --

    i.registerFactory(() => JobTrackingDatasource(SharedPreferencesAsync()));

    i.registerFactory(() => CloudTrackingDatasource(i.get()));

    i.registerFactory<JobTrackingRepository>(
      () => JobTrackingRepositoryImpl(i.get(), i.get(), i.get()),
    );

    // --

    i.registerFactory(() => const SearchStrategiesDatasource());

    i.registerFactory<SearchStrategiesRepository>(
      () => SearchStrategiesRepositoryImpl(i.get()),
    );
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
