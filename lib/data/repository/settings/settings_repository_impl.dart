import 'dart:async';

import 'package:recetas/core/core.dart';
import 'package:recetas/data/datasource/settings/datasources.dart';
import 'package:recetas/data/model/settings/models.dart';
import 'package:recetas/domain/model/settings/models.dart';
import 'package:recetas/domain/repository/settings/repositories.dart';

/// Implementación del repositorio de configuración que sincroniza estado en
/// memoria y persistencia local delegando el mapeo en [SettingsDto].
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._datasource);

  final SettingsDt _datasource;

  // Broadcast síncrono para que los listeners reaccionen en el mismo turno.
  final StreamController<AppSettings> _controller =
      StreamController<AppSettings>.broadcast(sync: true);

  AppSettings _current = const AppSettings();

  @override
  AppSettings get current => _current;

  @override
  Stream<AppSettings> get watch => _controller.stream;

  @override
  Future<void> init() async {
    _current = _datasource.readSettings().toDomain();
    AppHaptics.enabled = _current.hapticsEnabled;
    if (!_controller.isClosed) {
      _controller.add(_current);
    }
  }

  @override
  Future<void> setThemePreference(AppThemePreference preference) async {
    if (_current.themePreference == preference) return;
    _current = _current.copyWith(themePreference: preference);
    if (!_controller.isClosed) {
      _controller.add(_current);
    }
    final dto = SettingsDto.fromDomain(_current);
    await _datasource.writeThemeMode(
      dto.themeMode ?? AppThemePreference.system.name,
    );
  }

  @override
  Future<void> setLanguageCode(String? languageCode) async {
    if (_current.languageCode == languageCode) return;
    _current = _current.copyWith(languageCode: () => languageCode);
    if (!_controller.isClosed) {
      _controller.add(_current);
    }
    final dto = SettingsDto.fromDomain(_current);
    await _datasource.writeLanguageCode(dto.languageCode);
  }

  @override
  Future<void> toggleDefaultExtra(String extraId) async {
    final next = List<String>.from(_current.defaultExtraIds);
    if (next.contains(extraId)) {
      next.remove(extraId);
    } else {
      next.add(extraId);
    }
    _current = _current.copyWith(defaultExtraIds: next);
    if (!_controller.isClosed) {
      _controller.add(_current);
    }
    final dto = SettingsDto.fromDomain(_current);
    await _datasource.writeDefaultExtrasRaw(dto.defaultExtrasRaw ?? '');
  }

  @override
  Future<void> setNotificationPermission(
    AppNotificationPermissionState state,
  ) async {
    if (_current.notificationPermission == state) return;
    _current = _current.copyWith(notificationPermission: state);
    if (!_controller.isClosed) {
      _controller.add(_current);
    }
    final dto = SettingsDto.fromDomain(_current);
    await _datasource.writeNotificationPerm(
      dto.notificationPermRaw ?? AppNotificationPermissionState.unasked.name,
    );
  }

  @override
  Future<void> setHapticsEnabled(bool enabled) async {
    if (_current.hapticsEnabled == enabled) return;
    _current = _current.copyWith(hapticsEnabled: enabled);
    AppHaptics.enabled = enabled;
    if (!_controller.isClosed) {
      _controller.add(_current);
    }
    await _datasource.writeHapticsEnabled(enabled);
  }

  @override
  void dispose() {
    _controller.close();
  }
}
