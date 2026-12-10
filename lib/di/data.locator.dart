import 'package:recetas/data/datasource/batch/datasources.dart';
import 'package:recetas/data/datasource/catalog/datasources.dart';
import 'package:recetas/data/datasource/commerce/datasources.dart';
import 'package:recetas/data/datasource/dashboard/datasources.dart';
import 'package:recetas/data/datasource/device/datasources.dart';
import 'package:recetas/data/datasource/local/datasources.dart';
import 'package:recetas/data/datasource/onboarding/datasources.dart';
import 'package:recetas/data/datasource/settings/datasources.dart';
import 'package:recetas/data/repository/batch/repositories.dart';
import 'package:recetas/data/repository/catalog/repositories.dart';
import 'package:recetas/data/repository/commerce/repositories.dart';
import 'package:recetas/data/repository/dashboard/repositories.dart';
import 'package:recetas/data/repository/device/repositories.dart';
import 'package:recetas/data/repository/onboarding/repositories.dart';
import 'package:recetas/data/repository/settings/repositories.dart';
import 'package:recetas/di/locator.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/commerce/repositories.dart';
import 'package:recetas/domain/repository/dashboard/repositories.dart';
import 'package:recetas/domain/repository/device/repositories.dart';
import 'package:recetas/domain/repository/onboarding/repositories.dart';
import 'package:recetas/domain/repository/settings/repositories.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

/// Registra DataSources y Repositories como singletons e inicializa SQLite y preferencias.
Future<void> dataLocator({DatabaseFactory? dbFactory, String? dbPath}) async {
  final prefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<LocalPreferencesDt>(LocalPreferencesImplDt(prefs));

  final localDb = LocalDatabaseImplDt(
    databaseFactory: dbFactory,
    databasePath: dbPath,
  );
  await localDb.init();
  getIt.registerSingleton<LocalDatabaseDt>(localDb);

  // Settings
  getIt.registerLazySingleton<SettingsDt>(
    () => SettingsImplDt(getIt<LocalPreferencesDt>()),
  );
  getIt.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(getIt<SettingsDt>()),
  );

  // Onboarding
  getIt.registerLazySingleton<OnboardingDt>(
    () =>
        OnboardingImplDt(getIt<LocalPreferencesDt>(), getIt<LocalDatabaseDt>()),
  );
  getIt.registerLazySingleton<OnboardingRepository>(
    () => OnboardingRepositoryImpl(getIt<OnboardingDt>()),
  );

  // Catalog
  getIt.registerLazySingleton<CatalogDt>(
    () => CatalogImplDt(getIt<LocalDatabaseDt>()),
  );
  getIt.registerLazySingleton<CatalogRepository>(
    () => CatalogRepositoryImpl(getIt<CatalogDt>()),
    dispose: (repo) => repo.dispose(),
  );

  // Batch
  getIt.registerLazySingleton<BatchDt>(
    () => BatchImplDt(getIt<LocalDatabaseDt>()),
  );
  getIt.registerLazySingleton<BatchRepository>(
    () => BatchRepositoryImpl(getIt<BatchDt>()),
    dispose: (repo) => repo.dispose(),
  );

  // Commerce (ventas, lugares, entregas, cuadres)
  getIt.registerLazySingleton<CommerceDt>(
    () => CommerceImplDt(getIt<LocalDatabaseDt>()),
  );
  getIt.registerLazySingleton<CommerceRepository>(
    () => CommerceRepositoryImpl(getIt<CommerceDt>()),
    dispose: (repo) => repo.dispose(),
  );

  // Dispositivo: notificaciones locales (N1–N3) y multimedia (cámara/micrófono)
  // Cuando se inyecta dbFactory en pruebas de VM, se desactivan plugins nativos.
  final nativePluginsEnabled = dbFactory == null;
  getIt.registerLazySingleton<NotificationsDt>(
    () => NotificationsImplDt(enabled: nativePluginsEnabled),
    dispose: (dt) => dt.dispose(),
  );
  getIt.registerLazySingleton<NotificationsRepository>(
    () => NotificationsRepositoryImpl(getIt<NotificationsDt>()),
  );
  getIt.registerLazySingleton<MediaDt>(
    () => MediaImplDt(enabled: nativePluginsEnabled),
    dispose: (dt) => dt.dispose(),
  );
  getIt.registerLazySingleton<MediaRepository>(
    () => MediaRepositoryImpl(getIt<MediaDt>()),
  );

  // Dashboard
  getIt.registerLazySingleton<DashboardDt>(
    () => DashboardImplDt(getIt<LocalDatabaseDt>(), getIt<BatchDt>()),
  );
  getIt.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(getIt<DashboardDt>()),
    dispose: (repo) => repo.dispose(),
  );

  await getIt<SettingsRepository>().init();
  await getIt<OnboardingRepository>().init();
  await getIt<NotificationsRepository>().init();
  await getIt<MediaRepository>().init();
}
