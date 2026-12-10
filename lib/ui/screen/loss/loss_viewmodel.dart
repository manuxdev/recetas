import 'dart:async';

import 'package:recetas/domain/model/commerce/models.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:recetas/domain/repository/commerce/repositories.dart';
import 'package:recetas/domain/repository/device/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de S34 "Pérdida": registra mermas en casa o en un lugar con
/// descuento automático por orden FIFO y opción de deshacer.
class LossViewModel extends BaseViewModel with NavigatorMixin {
  LossViewModel(this._commerceRepository, this._notificationsRepository);

  final CommerceRepository _commerceRepository;
  final NotificationsRepository _notificationsRepository;

  LossContext? _context;
  bool _hasLoaded = false;
  bool _hasError = false;

  bool _isAtPlace = false;
  String? _selectedSellingPointId;
  String? _selectedProductId;
  int _units = 1;
  LossReason _reason = LossReason.broken;
  RecordedLoss? _lastRecorded;

  LossContext? get lossContext => _context;
  bool get hasLoaded => _hasLoaded;
  @override
  bool get hasError => _hasError;

  bool get isAtPlace => _isAtPlace;
  String? get selectedSellingPointId => _selectedSellingPointId;
  String? get selectedProductId => _selectedProductId;
  int get units => _units;
  LossReason get reason => _reason;
  RecordedLoss? get lastRecorded => _lastRecorded;

  List<SellingPoint> get places => _context?.places ?? const [];

  bool get hasAnyPlaces => places.isNotEmpty;

  /// Lista de productos para la ubicación actual (en casa o en el lugar elegido).
  List<LossProductStock> get currentProducts {
    final ctx = _context;
    if (ctx == null) return const [];
    if (!_isAtPlace) return ctx.homeProducts;
    final placeId = _selectedSellingPointId;
    if (placeId == null) return const [];
    return ctx.placeProductsByPointId[placeId] ?? const [];
  }

  /// Indica si existe al menos una unidad disponible en casa o en algún lugar.
  bool get hasAnyStockAnywhere {
    final ctx = _context;
    if (ctx == null) return false;
    if (ctx.homeProducts.any((p) => p.availableUnits > 0)) return true;
    for (final list in ctx.placeProductsByPointId.values) {
      if (list.any((p) => p.availableUnits > 0)) return true;
    }
    return false;
  }

  LossProductStock? get selectedProduct {
    for (final p in currentProducts) {
      if (p.productId == _selectedProductId) return p;
    }
    return null;
  }

  int get availableUnits => selectedProduct?.availableUnits ?? 0;

  int get lossCostCup {
    final p = selectedProduct;
    if (p == null || _units <= 0) return 0;
    return _units * p.unitCostCup;
  }

  bool get canSave =>
      selectedProduct != null &&
      availableUnits > 0 &&
      _units > 0 &&
      _units <= availableUnits &&
      !busy('loss_save');

  Future<void> init({
    String? initialSellingPointId,
    String? initialProductId,
    LossReason? initialReason,
  }) async {
    if (initialSellingPointId != null) {
      _isAtPlace = true;
      _selectedSellingPointId = initialSellingPointId;
      _reason = initialReason ?? LossReason.stale;
    } else if (initialReason != null) {
      _reason = initialReason;
    }
    if (initialProductId != null) {
      _selectedProductId = initialProductId;
    }
    await load();
  }

  Future<void> load() async {
    _hasError = false;
    try {
      _context = await runBusyFuture(
        _commerceRepository.getLossContext(),
        busyObject: 'loss_load',
      );
      _hasLoaded = true;
      _normalizeSelection();
      notifyListeners();
    } catch (_) {
      _hasError = true;
      notifyListeners();
    }
  }

  void _normalizeSelection() {
    final ctx = _context;
    if (ctx == null) return;

    if (_isAtPlace) {
      if (ctx.places.isEmpty) {
        _isAtPlace = false;
        _selectedSellingPointId = null;
      } else if (_selectedSellingPointId == null ||
          !ctx.places.any((p) => p.id == _selectedSellingPointId)) {
        // Prioriza el primer lugar con unidades disponibles.
        final withStock = ctx.places.where(
          (pl) => (ctx.placeProductsByPointId[pl.id] ?? const []).any(
            (p) => p.availableUnits > 0,
          ),
        );
        _selectedSellingPointId =
            (withStock.isNotEmpty ? withStock.first : ctx.places.first).id;
      }
    }

    final list = currentProducts;
    final currentMatch = list
        .where((p) => p.productId == _selectedProductId && p.availableUnits > 0)
        .toList();
    if (currentMatch.isEmpty) {
      final firstWithStock = list.where((p) => p.availableUnits > 0).toList();
      _selectedProductId = firstWithStock.isNotEmpty
          ? firstWithStock.first.productId
          : null;
    }

    final maxAvail = availableUnits;
    if (maxAvail <= 0) {
      _units = 0;
    } else {
      _units = _units.clamp(1, maxAvail);
    }
  }

  void setIsAtPlace(bool atPlace) {
    if (_isAtPlace == atPlace) return;
    if (atPlace && !hasAnyPlaces) return;
    _isAtPlace = atPlace;
    if (atPlace && _reason == LossReason.broken) {
      _reason = LossReason.stale;
    }
    _normalizeSelection();
    notifyListeners();
  }

  void selectPlace(String sellingPointId) {
    if (_selectedSellingPointId == sellingPointId) return;
    _selectedSellingPointId = sellingPointId;
    _normalizeSelection();
    notifyListeners();
  }

  void selectProduct(String productId) {
    final item = currentProducts
        .where((p) => p.productId == productId)
        .toList();
    if (item.isEmpty || item.first.availableUnits <= 0) return;
    _selectedProductId = productId;
    _units = 1.clamp(1, item.first.availableUnits);
    notifyListeners();
  }

  void setUnits(int value) {
    final maxAvail = availableUnits;
    if (maxAvail <= 0) return;
    _units = value.clamp(1, maxAvail);
    notifyListeners();
  }

  void selectReason(LossReason next) {
    if (_reason == next) return;
    _reason = next;
    notifyListeners();
  }

  Future<RecordedLoss?> saveLoss() async {
    final product = selectedProduct;
    if (!canSave || product == null) return null;

    final recorded = await runBusyFuture(
      _commerceRepository.recordLoss(
        LossDraft(
          sellingPointId: _isAtPlace ? _selectedSellingPointId : null,
          productId: product.productId,
          units: _units,
          reason: _reason,
        ),
      ),
      busyObject: 'loss_save',
    );
    _lastRecorded = recorded;
    await _notificationsRepository.playSound(BakerySound.lossSoftThud);
    await load();
    return recorded;
  }

  Future<void> undoLastLoss() async {
    final recorded = _lastRecorded;
    if (recorded == null) return;
    _lastRecorded = null;
    await runBusyFuture(
      _commerceRepository.undoLoss(recorded),
      busyObject: 'loss_undo',
    );
    await _notificationsRepository.playSound(BakerySound.undoWhoosh);
    await load();
  }

  void close() => navigationService.back();
}
