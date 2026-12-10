import 'dart:async';

import 'package:flutter/material.dart';
import 'package:recetas/app/app.router.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/model/settings/models.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/onboarding/repositories.dart';
import 'package:recetas/domain/repository/settings/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de S02 Ajustes (tasa USD, gastos fijos, avisos, tema, idioma, vibración y copia).
class SettingsViewModel extends BaseViewModel with NavigatorMixin {
  SettingsViewModel(
    this._settingsRepository,
    this._catalogRepository,
    this._onboardingRepository,
  ) {
    _settingsSub = _settingsRepository.watch.listen((_) => notifyListeners());
    _catalogSub = _catalogRepository.watchChanges.listen((_) {
      unawaited(loadRateData());
    });
  }

  final SettingsRepository _settingsRepository;
  final CatalogRepository _catalogRepository;
  final OnboardingRepository _onboardingRepository;

  StreamSubscription<AppSettings>? _settingsSub;
  StreamSubscription<void>? _catalogSub;

  ExchangeRate? _latestRate;
  List<ExchangeRate> _rateHistory = const [];
  bool _hasLoaded = false;

  ExchangeRate? get latestRate => _latestRate;
  List<ExchangeRate> get rateHistory => _rateHistory;
  bool get hasLoaded => _hasLoaded;
  int get currentUsdRateCup => _latestRate?.rateCupPerUsd ?? 0;

  ThemeMode get themeMode =>
      _settingsRepository.current.themePreference.toThemeMode();

  String get languageCode => _settingsRepository.current.languageCode ?? '';

  List<String> get defaultExtraIds =>
      _settingsRepository.current.defaultExtraIds;

  bool get hapticsEnabled => _settingsRepository.current.hapticsEnabled;

  bool get alertsGranted =>
      _settingsRepository.current.notificationPermission ==
      AppNotificationPermissionState.granted;

  bool get isSampleDataActive =>
      _onboardingRepository.current.isSampleDataActive;

  Future<void> init() async {
    await loadRateData();
  }

  Future<void> loadRateData() async {
    await runBusyFuture(() async {
      final results = await Future.wait([
        _catalogRepository.getLatestUsdRate(),
        _catalogRepository.getExchangeRateHistory(limit: 6),
      ]);
      _latestRate = results[0] as ExchangeRate?;
      _rateHistory = results[1] as List<ExchangeRate>;
      _hasLoaded = true;
    }());
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _settingsRepository.setThemePreference(mode.toDomainPreference());

  Future<void> setLanguageCode(String code) =>
      _settingsRepository.setLanguageCode(code.isEmpty ? null : code);

  Future<void> setHapticsEnabled(bool enabled) async {
    await _settingsRepository.setHapticsEnabled(enabled);
    // Confirma al instante con un toque al activarla.
    if (enabled) AppHaptics.tap();
  }

  Future<void> toggleDefaultExtra(String extraId) =>
      _settingsRepository.toggleDefaultExtra(extraId);

  Future<void> saveUsdRate(int rateCupPerUsd) async {
    await _catalogRepository.saveExchangeRate(rateCupPerUsd);
    await loadRateData();
  }

  Future<void> openNotificationPermission() async {
    await navigationService.navigateToNotificationPermissionView(
      fromBakeFlow: false,
    );
    notifyListeners();
  }

  Future<void> openGuideHub() => navigationService.navigateToGuideHubView();

  /// Ejecuta los pasos ligeros para armar el resumen de respaldo local (L6).
  Future<void> collectBackupStep() async {
    await _catalogRepository.getAllSupplies();
    await _catalogRepository.getProductsWithHomeStock();
  }

  Future<void> finalizeBackupStep() async {
    await _catalogRepository.getExchangeRateHistory(limit: 6);
  }

  Future<void> clearSampleData() async {
    await runBusyFuture(_onboardingRepository.clearSampleData());
    await loadRateData();
  }

  void goBack() => navigationService.back();

  @override
  void dispose() {
    _settingsSub?.cancel();
    _catalogSub?.cancel();
    super.dispose();
  }
}
