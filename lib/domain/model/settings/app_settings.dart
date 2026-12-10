/// Preferencia de tema elegida por el usuario en el dominio de la app.
/// Se mantiene en Dart puro para no acoplar la capa de dominio a Flutter UI.
enum AppThemePreference { system, light, dark }

/// Estado del permiso de avisos y alarmas exactas del sistema (S02 y S04).
enum AppNotificationPermissionState { unasked, granted, denied }

/// Modelo de dominio con la configuración global de la aplicación.
class AppSettings {
  const AppSettings({
    this.themePreference = AppThemePreference.system,
    this.languageCode,
    this.defaultExtraIds = const ['gas', 'bags'],
    this.notificationPermission = AppNotificationPermissionState.unasked,
    this.hapticsEnabled = true,
  });

  final AppThemePreference themePreference;

  /// Código de idioma (`es`, `en`) o `null` para seguir el idioma del teléfono.
  final String? languageCode;

  /// Identificadores de gastos extra marcados por defecto al hornear (`gas`, `power`, `bags`, `transport`).
  final List<String> defaultExtraIds;

  /// Estado conocido de permisos de avisos y alarmas exactas para el horno.
  final AppNotificationPermissionState notificationPermission;

  /// Activa una leve vibración física al presionar controles y tarjetas.
  final bool hapticsEnabled;

  AppSettings copyWith({
    AppThemePreference? themePreference,
    String? Function()? languageCode,
    List<String>? defaultExtraIds,
    AppNotificationPermissionState? notificationPermission,
    bool? hapticsEnabled,
  }) {
    return AppSettings(
      themePreference: themePreference ?? this.themePreference,
      languageCode: languageCode != null ? languageCode() : this.languageCode,
      defaultExtraIds: defaultExtraIds ?? this.defaultExtraIds,
      notificationPermission:
          notificationPermission ?? this.notificationPermission,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AppSettings) return false;
    if (other.themePreference != themePreference ||
        other.languageCode != languageCode ||
        other.notificationPermission != notificationPermission ||
        other.hapticsEnabled != hapticsEnabled ||
        other.defaultExtraIds.length != defaultExtraIds.length) {
      return false;
    }
    for (var i = 0; i < defaultExtraIds.length; i++) {
      if (other.defaultExtraIds[i] != defaultExtraIds[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    themePreference,
    languageCode,
    Object.hashAll(defaultExtraIds),
    notificationPermission,
    hapticsEnabled,
  );
}
