import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:recetas/domain/model/settings/models.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/device/repositories.dart';
import 'package:recetas/domain/repository/settings/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de S55 "Contar lo que hay": permite registrar la cantidad real
/// medida en el almacén y explicar cualquier diferencia.
class StockCountViewModel extends BaseViewModel with NavigatorMixin {
  StockCountViewModel(
    this._catalogRepository,
    this._notificationsRepository,
    this._settingsRepository,
  );

  final CatalogRepository _catalogRepository;
  final NotificationsRepository _notificationsRepository;
  final SettingsRepository _settingsRepository;

  Supply? _supply;
  double _measuredQuantity = 0;
  StockCountReason _reason = StockCountReason.countingError;
  bool _hasLoaded = false;
  bool _hasError = false;

  Supply? get supply => _supply;
  double get measuredQuantity => _measuredQuantity;
  StockCountReason get reason => _reason;
  bool get hasLoaded => _hasLoaded;
  @override
  bool get hasError => _hasError;

  double get appStock => _supply?.stockQuantity ?? 0;

  double get delta => _measuredQuantity - appStock;

  bool get hasDifference => delta.abs() >= 0.001;

  /// Tamaño de paso cómodo al tocar − / + según el tipo de unidad de compra.
  double get stepSize {
    final unit = _supply?.buyUnit.toLowerCase().trim() ?? '';
    if (unit == 'u' || unit == 'g' || unit == 'ml') return 1.0;
    return 0.25;
  }

  /// Costo estimado en CUP si el faltante se debió a deterioro o derrame.
  int get estimatedLossCup {
    final s = _supply;
    if (s == null ||
        _reason != StockCountReason.spoiledOrSpilled ||
        delta >= -0.001) {
      return 0;
    }
    return (-delta * s.lastPriceCup).round();
  }

  Future<void> init(String supplyId) async {
    _hasError = false;
    notifyListeners();
    try {
      final detail = await runBusyFuture(
        _catalogRepository.getSupplyDetail(supplyId),
        busyObject: 'stock_count_load',
      );
      if (detail == null) {
        _hasError = true;
      } else {
        _supply = detail.supply;
        _measuredQuantity = detail.supply.stockQuantity;
        _hasLoaded = true;
      }
    } catch (_) {
      _hasError = true;
    }
    notifyListeners();
  }

  void setMeasuredQuantity(double next) {
    final clamped = next < 0 ? 0.0 : next;
    _measuredQuantity = double.parse(clamped.toStringAsFixed(2));
    notifyListeners();
  }

  void stepMeasuredQuantity(int direction) {
    final next = _measuredQuantity + (direction * stepSize);
    setMeasuredQuantity(next);
  }

  void setReason(StockCountReason next) {
    if (_reason == next) return;
    _reason = next;
    notifyListeners();
  }

  Future<StockCountResult?> saveCount() async {
    final sup = _supply;
    if (sup == null) return null;
    final res = await runBusyFuture(
      _catalogRepository.recordStockCount(
        StockCountDraft(
          supplyId: sup.id,
          actualQuantity: _measuredQuantity,
          reason: _reason,
        ),
      ),
      busyObject: 'stock_count_save',
    );
    await _notificationsRepository.playSound(BakerySound.paperStamp);
    if (_settingsRepository.current.notificationPermission ==
        AppNotificationPermissionState.granted) {
      final shopping = await _catalogRepository.getShoppingList();
      if (shopping.isNotEmpty) {
        await _notificationsRepository.notifyLowStockItems(
          supplyNames: shopping.map((e) => e.supplyName).toList(),
          isEn: _settingsRepository.current.languageCode == 'en',
        );
      }
    }
    return res;
  }

  void close() => navigationService.back();
}
