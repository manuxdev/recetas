import 'dart:async';

import 'package:flutter/material.dart';
import 'package:recetas/domain/model/settings/models.dart';
import 'package:recetas/domain/repository/settings/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:stacked/stacked.dart';

enum GalleryPeriod { week, month }

enum GalleryPayment { cash, transfer }

enum GalleryLanguage { system, es, en }

/// Estado interactivo del catálogo de componentes (solo debug).
class ComponentGalleryViewModel extends BaseViewModel with NavigatorMixin {
  ComponentGalleryViewModel(this._settingsRepository)
    : _timerEndsAt = DateTime.now().add(
        const Duration(minutes: 12, seconds: 40),
      ),
      _timerTotal = const Duration(minutes: 15) {
    _settingsSub = _settingsRepository.watch.listen((_) => notifyListeners());
  }

  final SettingsRepository _settingsRepository;
  StreamSubscription<AppSettings>? _settingsSub;

  // Apariencia global
  ThemeMode get themeMode =>
      _settingsRepository.current.themePreference.toThemeMode();

  GalleryLanguage get language {
    final code = _settingsRepository.current.languageCode;
    return switch (code) {
      'es' => GalleryLanguage.es,
      'en' => GalleryLanguage.en,
      _ => GalleryLanguage.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _settingsRepository.setThemePreference(mode.toDomainPreference());

  Future<void> setLanguage(GalleryLanguage lang) {
    final code = switch (lang) {
      GalleryLanguage.system => null,
      GalleryLanguage.es => 'es',
      GalleryLanguage.en => 'en',
    };
    return _settingsRepository.setLanguageCode(code);
  }

  void goBack() => navigationService.back();

  // Steppers
  int _goodCount = 23;
  int _defectiveCount = 2;
  int get goodCount => _goodCount;
  int get defectiveCount => _defectiveCount;

  void setGoodCount(int value) {
    _goodCount = value;
    notifyListeners();
  }

  void setDefectiveCount(int value) {
    _defectiveCount = value;
    notifyListeners();
  }

  // Chips y selector segmentado
  GalleryPeriod _period = GalleryPeriod.week;
  GalleryPayment _payment = GalleryPayment.cash;
  Set<String> _liked = {'flavor', 'golden'};
  Set<String> _missed = {'sugar'};

  GalleryPeriod get period => _period;
  GalleryPayment get payment => _payment;
  Set<String> get liked => _liked;
  Set<String> get missed => _missed;

  void setPeriod(GalleryPeriod value) {
    _period = value;
    notifyListeners();
  }

  void setPayment(GalleryPayment value) {
    _payment = value;
    notifyListeners();
  }

  void setLiked(Set<String> value) {
    _liked = value;
    notifyListeners();
  }

  void setMissed(Set<String> value) {
    _missed = value;
    notifyListeners();
  }

  // Dinero con signo
  bool _isLoss = false;
  bool get isLoss => _isLoss;
  int get profitAmount => _isLoss ? -1200 : 4850;

  void toggleProfitLoss() {
    _isLoss = !_isLoss;
    notifyListeners();
  }

  // Selector de foto de producto
  int _selectedProduct = 0;
  int get selectedProduct => _selectedProduct;

  void selectProduct(int index) {
    _selectedProduct = index;
    notifyListeners();
  }

  // Temporizador
  DateTime _timerEndsAt;
  Duration _timerTotal;
  DateTime get timerEndsAt => _timerEndsAt;
  Duration get timerTotal => _timerTotal;

  void addFiveMinutes() {
    final base = _timerEndsAt.isAfter(DateTime.now())
        ? _timerEndsAt
        : DateTime.now();
    _timerEndsAt = base.add(const Duration(minutes: 5));
    _timerTotal += const Duration(minutes: 5);
    notifyListeners();
  }

  void finishTimerNow() {
    _timerEndsAt = DateTime.now().subtract(const Duration(seconds: 1));
    notifyListeners();
  }

  void resetTimer() {
    _timerTotal = const Duration(minutes: 15);
    _timerEndsAt = DateTime.now().add(const Duration(minutes: 12, seconds: 40));
    notifyListeners();
  }

  // Avisos
  final Set<String> _dismissedAlerts = {};
  bool isAlertDismissed(String id) => _dismissedAlerts.contains(id);
  bool get hasDismissedAlerts => _dismissedAlerts.isNotEmpty;

  void dismissAlert(String id) {
    _dismissedAlerts.add(id);
    notifyListeners();
  }

  void restoreAlerts() {
    _dismissedAlerts.clear();
    notifyListeners();
  }

  // Campos de monto y texto
  int _amountCup = 2500;
  int get amountCup => _amountCup;

  void setAmountCup(int value) {
    _amountCup = value;
    notifyListeners();
  }

  // Calificación con caras
  int _rating = 4;
  int get rating => _rating;

  void setRating(int value) {
    _rating = value;
    notifyListeners();
  }

  // Demo de Deshacer
  bool _demoSaleDeleted = false;
  bool get demoSaleDeleted => _demoSaleDeleted;

  void deleteDemoSale() {
    _demoSaleDeleted = true;
    notifyListeners();
  }

  void restoreDemoSale() {
    _demoSaleDeleted = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _settingsSub?.cancel();
    super.dispose();
  }
}
