import 'dart:math' as math;

import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:recetas/domain/model/settings/models.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/device/repositories.dart';
import 'package:recetas/domain/repository/settings/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de S29 "Cambios y percances de la tanda": permite activar hasta 5
/// ajustes con cálculo en vivo del impacto sobre el costo real por unidad.
class BatchEventsViewModel extends BaseViewModel with NavigatorMixin {
  BatchEventsViewModel(
    this._batchRepository,
    this._catalogRepository,
    this._notificationsRepository,
    this._settingsRepository,
  );

  static const int gasCostPerMinuteCup = 10;

  final BatchRepository _batchRepository;
  final CatalogRepository _catalogRepository;
  final NotificationsRepository _notificationsRepository;
  final SettingsRepository _settingsRepository;

  late String _batchId;
  BatchDetail? _detail;
  bool _hasLoaded = false;
  bool _hasError = false;

  // Estados de los 5 ajustes activables de S29
  bool _ingEnabled = false;
  int _ingIndex = 0;
  double _ingDelta = 0.25;

  bool _burnedEnabled = false;
  int _burnedUnits = 4;

  bool _ovenEnabled = false;
  int _extraOvenMin = 5;

  bool _priceEnabled = false;
  int _priceIngIndex = 0;
  int _overridePriceCup = 600;

  bool _yieldEnabled = false;
  int _extraYieldUnits = 5;

  BatchDetail? get detail => _detail;
  bool get hasLoaded => _hasLoaded;
  @override
  bool get hasError => _hasError;

  List<BatchIngredientLine> get ingredients => _detail?.ingredients ?? const [];

  BatchIngredientLine? get selectedIng => ingredients.isNotEmpty
      ? ingredients[_ingIndex.clamp(0, ingredients.length - 1)]
      : null;

  BatchIngredientLine? get selectedPriceIng => ingredients.isNotEmpty
      ? ingredients[_priceIngIndex.clamp(0, ingredients.length - 1)]
      : null;

  bool get ingEnabled => _ingEnabled && selectedIng != null;
  double get ingDelta => _ingDelta;

  bool get burnedEnabled => _burnedEnabled;
  int get burnedUnits => _burnedUnits;

  bool get ovenEnabled => _ovenEnabled;
  int get extraOvenMin => _extraOvenMin;

  bool get priceEnabled => _priceEnabled && selectedPriceIng != null;
  int get overridePriceCup => _overridePriceCup;

  bool get yieldEnabled => _yieldEnabled;
  int get extraYieldUnits => _extraYieldUnits;

  int get activeChangesCount =>
      (ingEnabled ? 1 : 0) +
      (_burnedEnabled ? 1 : 0) +
      (_ovenEnabled ? 1 : 0) +
      (priceEnabled ? 1 : 0) +
      (_yieldEnabled ? 1 : 0);

  int get baseTotalCostCup => _detail?.baseRecipeTotalCostCup ?? 0;
  int get baseUnits => math.max(1, _detail?.baseExpectedUnits ?? 1);
  double get baseUnitCost => baseTotalCostCup / baseUnits;
  int get baseUnitCostRounded => baseUnitCost.round();
  int get productPriceCup => _detail?.productDefaultPriceCup ?? 0;

  int get _ingCostDelta {
    final ing = selectedIng;
    if (!ingEnabled || ing == null) return 0;
    return (_ingDelta * ing.conversionFactorToBuyUnit * ing.frozenUnitPriceCup)
        .round();
  }

  int get _ovenCostDelta =>
      _ovenEnabled ? _extraOvenMin * gasCostPerMinuteCup : 0;

  int get _priceCostDelta {
    final ing = selectedPriceIng;
    if (!priceEnabled || ing == null) return 0;
    return ((_overridePriceCup - ing.frozenUnitPriceCup) *
            ing.quantityInBuyUnit)
        .round();
  }

  int get projectedTotalCostCup => math.max(
    0,
    baseTotalCostCup + _ingCostDelta + _ovenCostDelta + _priceCostDelta,
  );

  int get projectedGoodUnits => math.max(
    1,
    baseUnits -
        (_burnedEnabled ? _burnedUnits : 0) +
        (_yieldEnabled ? _extraYieldUnits : 0),
  );

  double get projectedUnitCost => projectedTotalCostCup / projectedGoodUnits;

  int get projectedUnitCostRounded => projectedUnitCost.round();

  int get unitCostDeltaRounded =>
      projectedUnitCostRounded - baseUnitCostRounded;

  /// Impacto aislado de cada ajuste sobre el costo por unidad para mostrar su badge ↑/↓.
  double impactForKind(BatchEventKind kind) {
    var total = baseTotalCostCup;
    var units = baseUnits;
    switch (kind) {
      case BatchEventKind.ingredientDelta:
        final ing = selectedIng;
        if (ing != null) {
          total +=
              (_ingDelta *
                      ing.conversionFactorToBuyUnit *
                      ing.frozenUnitPriceCup)
                  .round();
        }
      case BatchEventKind.burnedLost:
        units = math.max(1, units - _burnedUnits);
      case BatchEventKind.extraOvenMin:
        total += _extraOvenMin * gasCostPerMinuteCup;
      case BatchEventKind.priceOverride:
        final ing = selectedPriceIng;
        if (ing != null) {
          total +=
              ((_overridePriceCup - ing.frozenUnitPriceCup) *
                      ing.quantityInBuyUnit)
                  .round();
        }
      case BatchEventKind.extraYield:
        units += _extraYieldUnits;
    }
    return (total / units) - baseUnitCost;
  }

  double get ingStep {
    final u = selectedIng?.unit.toLowerCase() ?? '';
    return (u == 'u' || u == 'unidad' || u == 'unidades') ? 1.0 : 0.25;
  }

  Future<void> init(String batchId) async {
    _batchId = batchId;
    await load();
  }

  Future<void> load() async {
    _hasError = false;
    try {
      final loaded = await runBusyFuture(
        _batchRepository.getBatchDetail(_batchId),
        busyObject: 'batch_events_load',
      );
      _detail = loaded;
      if (loaded != null) {
        _hydrateFromDetail(loaded);
      }
      _hasLoaded = true;
      notifyListeners();
    } catch (_) {
      _hasError = true;
      notifyListeners();
    }
  }

  void _hydrateFromDetail(BatchDetail loaded) {
    final ings = loaded.ingredients;
    if (ings.isNotEmpty) {
      // Elegir un ingrediente con peso relevante por defecto.
      _ingIndex = ings.length > 2 ? 2 : 0;
      _priceIngIndex = 0;
      _overridePriceCup = ings[_priceIngIndex].frozenUnitPriceCup + 50;
    }

    _ingEnabled = false;
    _burnedEnabled = false;
    _ovenEnabled = false;
    _priceEnabled = false;
    _yieldEnabled = false;

    for (final ev in loaded.events) {
      switch (ev.kind) {
        case BatchEventKind.ingredientDelta:
          _ingEnabled = true;
          _ingDelta = ev.deltaValue == 0 ? 0.25 : ev.deltaValue;
          final idx = ings.indexWhere(
            (i) =>
                (ev.supplyId != null && i.supplyId == ev.supplyId) ||
                (ev.supplyName != null && i.supplyName == ev.supplyName),
          );
          if (idx >= 0) _ingIndex = idx;
        case BatchEventKind.burnedLost:
          _burnedEnabled = true;
          _burnedUnits = ev.deltaValue.round().clamp(1, 999);
        case BatchEventKind.extraOvenMin:
          _ovenEnabled = true;
          _extraOvenMin = ev.deltaValue.round().clamp(1, 180);
        case BatchEventKind.priceOverride:
          _priceEnabled = true;
          _overridePriceCup = ev.deltaValue.round().clamp(1, 999999);
          final idx = ings.indexWhere(
            (i) =>
                (ev.supplyId != null && i.supplyId == ev.supplyId) ||
                (ev.supplyName != null && i.supplyName == ev.supplyName),
          );
          if (idx >= 0) _priceIngIndex = idx;
        case BatchEventKind.extraYield:
          _yieldEnabled = true;
          _extraYieldUnits = ev.deltaValue.round().clamp(1, 999);
      }
    }
  }

  void toggleIng() {
    if (selectedIng == null) return;
    _ingEnabled = !_ingEnabled;
    notifyListeners();
  }

  void selectIngIndex(int idx) {
    if (idx < 0 || idx >= ingredients.length) return;
    _ingIndex = idx;
    _ingDelta = ingStep;
    notifyListeners();
  }

  void stepIngDelta(int direction) {
    final step = ingStep;
    var next = double.parse(
      (_ingDelta + (direction * step)).toStringAsFixed(2),
    );
    if (next == 0) {
      next = double.parse((next + (direction * step)).toStringAsFixed(2));
    }
    final minVal = -(selectedIng?.quantity ?? 1.0) + step;
    if (next < minVal && direction < 0) return;
    if (next > 50) return;
    _ingDelta = next;
    notifyListeners();
  }

  void toggleBurned() {
    _burnedEnabled = !_burnedEnabled;
    notifyListeners();
  }

  void setBurnedUnits(int next) {
    final maxBurned = math.max(1, baseUnits - 1);
    _burnedUnits = next.clamp(1, maxBurned);
    notifyListeners();
  }

  void toggleOven() {
    _ovenEnabled = !_ovenEnabled;
    notifyListeners();
  }

  void setExtraOvenMin(int next) {
    _extraOvenMin = next.clamp(1, 180);
    notifyListeners();
  }

  void togglePrice() {
    if (selectedPriceIng == null) return;
    _priceEnabled = !_priceEnabled;
    notifyListeners();
  }

  void selectPriceIngIndex(int idx) {
    if (idx < 0 || idx >= ingredients.length) return;
    _priceIngIndex = idx;
    _overridePriceCup = ingredients[idx].frozenUnitPriceCup + 50;
    notifyListeners();
  }

  void setOverridePriceCup(int next) {
    _overridePriceCup = next.clamp(1, 999999);
    notifyListeners();
  }

  void toggleYield() {
    _yieldEnabled = !_yieldEnabled;
    notifyListeners();
  }

  void setExtraYieldUnits(int next) {
    _extraYieldUnits = next.clamp(1, 500);
    notifyListeners();
  }

  Future<bool> save() async {
    final d = _detail;
    if (d == null) return false;

    final drafts = <BatchEventDraft>[];
    if (ingEnabled && selectedIng != null) {
      final ing = selectedIng!;
      drafts.add(
        BatchEventDraft(
          kind: BatchEventKind.ingredientDelta,
          supplyId: ing.supplyId,
          supplyName: ing.supplyName,
          unit: ing.unit,
          deltaValue: _ingDelta,
          baseValue: ing.quantity,
          costDeltaCup: _ingCostDelta,
          unitsDelta: 0,
        ),
      );
    }
    if (_burnedEnabled && _burnedUnits > 0) {
      drafts.add(
        BatchEventDraft(
          kind: BatchEventKind.burnedLost,
          unit: 'u',
          deltaValue: _burnedUnits.toDouble(),
          costDeltaCup: 0,
          unitsDelta: -_burnedUnits,
        ),
      );
    }
    if (_ovenEnabled && _extraOvenMin > 0) {
      drafts.add(
        BatchEventDraft(
          kind: BatchEventKind.extraOvenMin,
          unit: 'min',
          deltaValue: _extraOvenMin.toDouble(),
          costDeltaCup: _ovenCostDelta,
          unitsDelta: 0,
        ),
      );
    }
    if (priceEnabled && selectedPriceIng != null) {
      final ing = selectedPriceIng!;
      drafts.add(
        BatchEventDraft(
          kind: BatchEventKind.priceOverride,
          supplyId: ing.supplyId,
          supplyName: ing.supplyName,
          unit: ing.unit,
          deltaValue: _overridePriceCup.toDouble(),
          baseValue: ing.frozenUnitPriceCup.toDouble(),
          costDeltaCup: _priceCostDelta,
          unitsDelta: 0,
        ),
      );
    }
    if (_yieldEnabled && _extraYieldUnits > 0) {
      drafts.add(
        BatchEventDraft(
          kind: BatchEventKind.extraYield,
          unit: 'u',
          deltaValue: _extraYieldUnits.toDouble(),
          costDeltaCup: 0,
          unitsDelta: _extraYieldUnits,
        ),
      );
    }

    await runBusyFuture(
      _batchRepository.saveBatchEvents(batchId: _batchId, events: drafts),
      busyObject: 'batch_events_save',
    );
    await _notificationsRepository.playSound(BakerySound.lossSoftThud);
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
    navigationService.back();
    return true;
  }

  void close() => navigationService.back();
}
