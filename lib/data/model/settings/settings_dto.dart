import 'package:recetas/domain/model/settings/models.dart';

/// DTO de transferencia para persistir y leer la configuración de la app.
/// Encapsula la conversión hacia y desde el modelo de dominio [AppSettings].
class SettingsDto {
  const SettingsDto({
    this.themeMode,
    this.languageCode,
    this.defaultExtrasRaw,
    this.notificationPermRaw,
    this.hapticsEnabled,
  });

  factory SettingsDto.fromMap(Map<String, Object?> map) {
    return SettingsDto(
      themeMode: map['themeMode'] as String?,
      languageCode: map['languageCode'] as String?,
      defaultExtrasRaw: map['defaultExtrasRaw'] as String?,
      notificationPermRaw: map['notificationPermRaw'] as String?,
      hapticsEnabled: map['hapticsEnabled'] as bool?,
    );
  }

  factory SettingsDto.fromDomain(AppSettings settings) {
    return SettingsDto(
      themeMode: settings.themePreference.name,
      languageCode: settings.languageCode,
      defaultExtrasRaw: settings.defaultExtraIds.join(','),
      notificationPermRaw: settings.notificationPermission.name,
      hapticsEnabled: settings.hapticsEnabled,
    );
  }

  final String? themeMode;
  final String? languageCode;
  final String? defaultExtrasRaw;
  final String? notificationPermRaw;
  final bool? hapticsEnabled;

  Map<String, Object?> toMap() {
    return {
      'themeMode': themeMode,
      'languageCode': languageCode,
      'defaultExtrasRaw': defaultExtrasRaw,
      'notificationPermRaw': notificationPermRaw,
      'hapticsEnabled': hapticsEnabled,
    };
  }

  /// Convierte el DTO crudo al modelo de dominio con valores por defecto seguros.
  AppSettings toDomain() {
    final preference = switch (themeMode) {
      'light' => AppThemePreference.light,
      'dark' => AppThemePreference.dark,
      _ => AppThemePreference.system,
    };
    final validLocale = switch (languageCode) {
      'es' || 'en' => languageCode,
      _ => null,
    };
    final extras = defaultExtrasRaw == null
        ? const ['gas', 'bags']
        : (defaultExtrasRaw!.isEmpty
              ? const <String>[]
              : defaultExtrasRaw!
                    .split(',')
                    .where((e) => e.isNotEmpty)
                    .toList());
    final perm = switch (notificationPermRaw) {
      'granted' => AppNotificationPermissionState.granted,
      'denied' => AppNotificationPermissionState.denied,
      _ => AppNotificationPermissionState.unasked,
    };
    return AppSettings(
      themePreference: preference,
      languageCode: validLocale,
      defaultExtraIds: extras,
      notificationPermission: perm,
      hapticsEnabled: hapticsEnabled ?? true,
    );
  }
}
