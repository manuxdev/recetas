import 'package:recetas/domain/model/settings/models.dart';

/// Contrato de dominio para leer, observar y persistir la configuración global.
abstract class SettingsRepository {
  AppSettings get current;

  Stream<AppSettings> get watch;

  Future<void> init();

  Future<void> setThemePreference(AppThemePreference preference);

  Future<void> setLanguageCode(String? languageCode);

  Future<void> toggleDefaultExtra(String extraId);

  Future<void> setNotificationPermission(AppNotificationPermissionState state);

  Future<void> setHapticsEnabled(bool enabled);

  void dispose();
}
