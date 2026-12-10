import 'package:flutter/material.dart';
import 'package:recetas/domain/model/settings/models.dart';

/// Mapeo en capa de presentación entre preferencias de dominio y tipos Flutter.
extension AppThemePreferenceUiX on AppThemePreference {
  ThemeMode toThemeMode() {
    return switch (this) {
      AppThemePreference.system => ThemeMode.system,
      AppThemePreference.light => ThemeMode.light,
      AppThemePreference.dark => ThemeMode.dark,
    };
  }
}

extension ThemeModeDomainX on ThemeMode {
  AppThemePreference toDomainPreference() {
    return switch (this) {
      ThemeMode.system => AppThemePreference.system,
      ThemeMode.light => AppThemePreference.light,
      ThemeMode.dark => AppThemePreference.dark,
    };
  }
}

extension AppSettingsUiX on AppSettings {
  Locale? toLocale() => languageCode != null ? Locale(languageCode!) : null;
}
