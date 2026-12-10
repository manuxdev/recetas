import 'package:recetas/data/model/settings/models.dart';

/// Contrato del DataSource de configuración global.
abstract class SettingsDt {
  static const String themeModeKey = 'settings_theme_mode';
  static const String localeKey = 'settings_locale_code';
  static const String defaultExtrasKey = 'settings_default_extras';
  static const String notificationPermKey = 'settings_notification_perm';
  static const String hapticsEnabledKey = 'settings_haptics_enabled';

  SettingsDto readSettings();

  Future<void> writeThemeMode(String modeName);

  Future<void> writeLanguageCode(String? code);

  Future<void> writeDefaultExtrasRaw(String raw);

  Future<void> writeNotificationPerm(String value);

  Future<void> writeHapticsEnabled(bool enabled);
}
