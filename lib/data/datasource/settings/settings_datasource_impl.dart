import 'package:recetas/data/datasource/local/datasources.dart';
import 'package:recetas/data/datasource/settings/settings_datasource.dart';
import 'package:recetas/data/model/settings/models.dart';

/// Implementación del DataSource de configuración usando [LocalPreferencesDt].
class SettingsImplDt implements SettingsDt {
  SettingsImplDt(this._localPreferences);

  final LocalPreferencesDt _localPreferences;

  @override
  SettingsDto readSettings() {
    return SettingsDto(
      themeMode: _localPreferences.getString(SettingsDt.themeModeKey),
      languageCode: _localPreferences.getString(SettingsDt.localeKey),
      defaultExtrasRaw: _localPreferences.getString(
        SettingsDt.defaultExtrasKey,
      ),
      notificationPermRaw: _localPreferences.getString(
        SettingsDt.notificationPermKey,
      ),
      hapticsEnabled: _localPreferences.getBool(SettingsDt.hapticsEnabledKey),
    );
  }

  @override
  Future<void> writeThemeMode(String modeName) {
    return _localPreferences.setString(SettingsDt.themeModeKey, modeName);
  }

  @override
  Future<void> writeLanguageCode(String? code) {
    if (code == null) {
      return _localPreferences.remove(SettingsDt.localeKey);
    }
    return _localPreferences.setString(SettingsDt.localeKey, code);
  }

  @override
  Future<void> writeDefaultExtrasRaw(String raw) {
    return _localPreferences.setString(SettingsDt.defaultExtrasKey, raw);
  }

  @override
  Future<void> writeNotificationPerm(String value) {
    return _localPreferences.setString(SettingsDt.notificationPermKey, value);
  }

  @override
  Future<void> writeHapticsEnabled(bool enabled) {
    return _localPreferences.setBool(SettingsDt.hapticsEnabledKey, enabled);
  }
}
