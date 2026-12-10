import 'dart:async';

import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/model/commerce/models.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/commerce/repositories.dart';
import 'package:recetas/domain/repository/device/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:stacked/stacked.dart';

/// Producto con tandas completadas disponibles para la pantalla Vender (S31).
class QuickSaleProductOption {
  const QuickSaleProductOption({
    required this.product,
    required this.availableAtHome,
    required this.batches,
  });

  final Product product;
  final int availableAtHome;
  final List<SaleBatchOption> batches;
}

/// ViewModel de Vender (S31) con reparto FIFO automático y cálculo de ganancia.
class QuickSaleViewModel extends BaseViewModel with NavigatorMixin {
  QuickSaleViewModel(
    this._catalogRepository,
    this._commerceRepository,
    this._batchRepository,
    this._notificationsRepository,
  );

  final CatalogRepository _catalogRepository;
  final CommerceRepository _commerceRepository;
  final BatchRepository _batchRepository;
  final NotificationsRepository _notificationsRepository;

  List<QuickSaleProductOption> _products = const [];
  String? _selectedProductId;
  int _units = 1;
  SalePriceMode _priceMode = SalePriceMode.perUnit;
  int _unitPriceCup = 100;
  int _totalPriceCup = 100;
  PaymentMethod _paymentMethod = PaymentMethod.cash;
  String? _preferredBatchId;
  bool _oversellConfirmed = false;
  int _usdRate = 980;
  RecordedSale? _lastRecorded;

  List<QuickSaleProductOption> get products => _products;
  String? get selectedProductId => _selectedProductId;
  int get units => _units;
  SalePriceMode get priceMode => _priceMode;
  int get unitPriceInputCup => _unitPriceCup;
  int get totalPriceInputCup => _totalPriceCup;
  PaymentMethod get paymentMethod => _paymentMethod;
  String? get preferredBatchId => _preferredBatchId;
  int get usdRate => _usdRate;
  RecordedSale? get lastRecorded => _lastRecorded;

  QuickSaleProductOption? get selectedOption {
    for (final item in _products) {
      if (item.product.id == _selectedProductId) return item;
    }
    return _products.isNotEmpty ? _products.first : null;
  }

  int get availableAtHome => selectedOption?.availableAtHome ?? 0;

  bool get isOverselling => _units > availableAtHome;

  bool get shouldShowOversellBanner => isOverselling && !_oversellConfirmed;

  int get effectiveTotalAmountCup => _priceMode == SalePriceMode.perUnit
      ? _units * _unitPriceCup
      : _totalPriceCup;

  double get effectiveUnitPriceCup => _priceMode == SalePriceMode.perUnit
      ? _unitPriceCup.toDouble()
      : (_units > 0 ? _totalPriceCup / _units : 0);

  /// Reparto FIFO en tiempo real de las unidades seleccionadas entre tandas.
  List<BatchAllocationPart> get batchAllocations {
    final option = selectedOption;
    if (option == null || option.batches.isEmpty || _units <= 0) {
      return const [];
    }

    final ordered = List<SaleBatchOption>.from(option.batches);
    if (_preferredBatchId != null) {
      final idx = ordered.indexWhere((b) => b.batchId == _preferredBatchId);
      if (idx > 0) {
        final chosen = ordered.removeAt(idx);
        ordered.insert(0, chosen);
      }
    }

    final parts = <BatchAllocationPart>[];
    var left = _units;
    for (final b in ordered) {
      if (left <= 0) break;
      final take = left < b.availableAtHome ? left : b.availableAtHome;
      if (take > 0) {
        parts.add(
          BatchAllocationPart(
            batchId: b.batchId,
            batchNumber: b.batchNumber,
            completedAt: b.completedAt,
            units: take,
            unitCostCup: b.unitCostCup,
            totalCostCup: b.totalCostCup,
            goodUnits: b.goodUnits,
          ),
        );
        left -= take;
      }
    }

    if (left > 0) {
      final fallback = option.batches.last;
      parts.add(
        BatchAllocationPart(
          batchId: fallback.batchId,
          batchNumber: fallback.batchNumber,
          completedAt: fallback.completedAt,
          units: left,
          unitCostCup: fallback.unitCostCup,
          totalCostCup: fallback.totalCostCup,
          goodUnits: fallback.goodUnits,
          isUnbackedOversell: true,
        ),
      );
    }
    return parts;
  }

  /// Ganancia real estimada descontando el costo proporcional exacto de cada tanda asignada.
  int get estimatedProfitCup {
    final cost = batchAllocations.fold<int>(
      0,
      (sum, part) =>
          sum +
          (part.totalCostCup > 0
              ? BatchCostMath.proportionalCostCup(
                  units: part.units,
                  totalCostCup: part.totalCostCup,
                  goodUnits: part.goodUnits,
                )
              : part.units * part.unitCostCup),
    );
    return effectiveTotalAmountCup - cost;
  }

  Future<void> init({String? initialProductId}) async {
    await load(initialProductId: initialProductId);
    // Avisa a la guía: los controles ya están montados.
    notifyGuideSegmentReady('quick_sale');
  }

  Future<void> load({String? initialProductId}) async {
    final allProducts = await runBusyFuture(
      _catalogRepository.getProductsWithHomeStock(),
      busyObject: 'quick_sale_load',
    );
    final rate = await _catalogRepository.getLatestUsdRate();
    _usdRate = rate?.rateCupPerUsd ?? 980;

    final allBatches = await _batchRepository.getAllBatches();
    final completedProductIds = allBatches
        .where((b) => b.status.name == 'completed')
        .map((b) => b.productId)
        .toSet();

    final list = <QuickSaleProductOption>[];
    for (final item in allProducts) {
      if (!completedProductIds.contains(item.product.id) &&
          item.availableAtHome <= 0) {
        continue;
      }
      final batches = await _commerceRepository.getSaleBatchesForProduct(
        item.product.id,
      );
      list.add(
        QuickSaleProductOption(
          product: item.product,
          availableAtHome: item.availableAtHome,
          batches: batches,
        ),
      );
    }

    _products = list;
    if (list.isNotEmpty) {
      final candidateId = initialProductId ?? _selectedProductId;
      final match = list.where((p) => p.product.id == candidateId).toList();
      final chosen = match.isNotEmpty
          ? match.first
          : list.firstWhere(
              (p) => p.availableAtHome > 0,
              orElse: () => list.first,
            );
      final changedProduct = _selectedProductId != chosen.product.id;
      _selectedProductId = chosen.product.id;
      if (changedProduct) {
        _applyDefaultForSelected(chosen);
      }
    } else {
      _selectedProductId = null;
    }
    notifyListeners();
  }

  void _applyDefaultForSelected(QuickSaleProductOption chosen) {
    _preferredBatchId = null;
    _oversellConfirmed = false;
    _unitPriceCup = chosen.product.defaultPriceCup;
    final defaultUnits = chosen.availableAtHome > 0
        ? (chosen.availableAtHome >= 10 ? 10 : chosen.availableAtHome)
        : 1;
    _units = defaultUnits;
    _totalPriceCup = _units * _unitPriceCup;
  }

  void selectProduct(String productId) {
    if (_selectedProductId == productId) return;
    _selectedProductId = productId;
    final opt = selectedOption;
    if (opt != null) {
      _applyDefaultForSelected(opt);
    }
    notifyListeners();
  }

  void setUnits(int next) {
    final safe = next < 1 ? 1 : next;
    _units = safe;
    if (_units <= availableAtHome) {
      _oversellConfirmed = false;
    }
    if (_priceMode == SalePriceMode.perUnit) {
      _totalPriceCup = _units * _unitPriceCup;
    }
    notifyListeners();
  }

  void lowerToAvailable() {
    if (availableAtHome <= 0) return;
    _units = availableAtHome;
    _oversellConfirmed = false;
    if (_priceMode == SalePriceMode.perUnit) {
      _totalPriceCup = _units * _unitPriceCup;
    }
    notifyListeners();
  }

  void confirmOversell() {
    _oversellConfirmed = true;
    notifyListeners();
  }

  void setPreferredBatch(String? batchId) {
    _preferredBatchId = batchId;
    notifyListeners();
  }

  void setPriceMode(SalePriceMode mode) {
    if (_priceMode == mode) return;
    if (mode == SalePriceMode.total) {
      _totalPriceCup = _units * _unitPriceCup;
    } else {
      _unitPriceCup = _units > 0 ? (_totalPriceCup / _units).round() : 0;
    }
    _priceMode = mode;
    notifyListeners();
  }

  void setAmountFromKeypad(int entered) {
    if (_priceMode == SalePriceMode.perUnit) {
      _unitPriceCup = entered;
      _totalPriceCup = _units * entered;
    } else {
      _totalPriceCup = entered;
      if (_units > 0) {
        _unitPriceCup = (entered / _units).round();
      }
    }
    notifyListeners();
  }

  void setPaymentMethod(PaymentMethod method) {
    if (_paymentMethod == method) return;
    _paymentMethod = method;
    notifyListeners();
  }

  Future<RecordedSale?> saveSale() async {
    final option = selectedOption;
    if (option == null || _units <= 0 || effectiveTotalAmountCup <= 0) {
      return null;
    }

    final recorded = await runBusyFuture(
      _commerceRepository.recordQuickSale(
        QuickSaleDraft(
          productId: option.product.id,
          totalUnits: _units,
          totalAmountCup: effectiveTotalAmountCup,
          paymentMethod: _paymentMethod,
          preferredFirstBatchId: _preferredBatchId,
        ),
      ),
      busyObject: 'quick_sale_save',
    );
    _lastRecorded = recorded;
    await _notificationsRepository.playSound(BakerySound.cashRegister);
    await load(initialProductId: option.product.id);
    return recorded;
  }

  Future<void> undoLastSale() async {
    final recorded = _lastRecorded;
    if (recorded == null) return;
    _lastRecorded = null;
    await runBusyFuture(
      _commerceRepository.undoQuickSale(recorded),
      busyObject: 'quick_sale_undo',
    );
    await _notificationsRepository.playSound(BakerySound.undoWhoosh);
    await load(initialProductId: recorded.productId);
  }

  void openMixedSale() {
    navigationService.replaceWithMixedSaleView();
  }

  void openBakeFlow() {
    navigationService.navigateToBakeSelectView();
  }

  void close() {
    navigationService.back();
  }
}
