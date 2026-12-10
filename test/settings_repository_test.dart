import 'package:flutter_test/flutter_test.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/data/datasource/local/datasources.dart';
import 'package:recetas/data/datasource/settings/datasources.dart';
import 'package:recetas/data/model/settings/models.dart';
import 'package:recetas/data/repository/settings/repositories.dart';
import 'package:recetas/domain/model/settings/models.dart';
import 'package:recetas/domain/repository/settings/repositories.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'SettingsDto convierte valores válidos y desconocidos de forma segura',
    () {
      const valid = SettingsDto(themeMode: 'dark', languageCode: 'en');
      expect(
        valid.toDomain(),
        const AppSettings(
          themePreference: AppThemePreference.dark,
          languageCode: 'en',
        ),
      );

      const invalid = SettingsDto(themeMode: 'unknown', languageCode: 'fr');
      expect(
        invalid.toDomain(),
        const AppSettings(
          themePreference: AppThemePreference.system,
          languageCode: null,
        ),
      );
    },
  );

  test(
    'SettingsRepositoryImpl lee, persiste y emite cambios por watch en la cadena completa',
    () async {
      SharedPreferences.setMockInitialValues({
        SettingsDt.themeModeKey: 'light',
        SettingsDt.localeKey: 'es',
      });
      final prefs = await SharedPreferences.getInstance();
      final localDt = LocalPreferencesImplDt(prefs);
      final settingsDt = SettingsImplDt(localDt);
      final SettingsRepository repo = SettingsRepositoryImpl(settingsDt);

      final emitted = <AppSettings>[];
      final sub = repo.watch.listen(emitted.add);

      await repo.init();
      expect(
        repo.current,
        const AppSettings(
          themePreference: AppThemePreference.light,
          languageCode: 'es',
        ),
      );

      await repo.setThemePreference(AppThemePreference.dark);
      await repo.setLanguageCode('en');
      await repo.setLanguageCode(null);

      expect(emitted.length, 4);
      expect(emitted.last.themePreference, AppThemePreference.dark);
      expect(emitted.last.languageCode, isNull);
      expect(localDt.getString(SettingsDt.themeModeKey), 'dark');
      expect(localDt.getString(SettingsDt.localeKey), isNull);

      // Vibración táctil: por defecto activa y sincronizada con AppHaptics.
      expect(repo.current.hapticsEnabled, isTrue);
      expect(AppHaptics.enabled, isTrue);

      await repo.setHapticsEnabled(false);
      expect(repo.current.hapticsEnabled, isFalse);
      expect(AppHaptics.enabled, isFalse);
      expect(localDt.getBool(SettingsDt.hapticsEnabledKey), isFalse);
      expect(emitted.last.hapticsEnabled, isFalse);

      await repo.setHapticsEnabled(true);
      expect(repo.current.hapticsEnabled, isTrue);
      expect(AppHaptics.enabled, isTrue);
      expect(localDt.getBool(SettingsDt.hapticsEnabledKey), isTrue);

      await sub.cancel();
      repo.dispose();
    },
  );
}
