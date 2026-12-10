import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/model/commerce/models.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/commerce/repositories.dart';
import 'package:recetas/domain/repository/device/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:stacked/stacked.dart';

/// Producto elegible dentro de S32 Venta mixta.
class MixedSaleProductRow {
  const MixedSaleProductRow({
    required this.product,
    required this.availableAtHome,
  });

  final Product product;
  final int availableAtHome;
}

/// ViewModel de S32 "Venta mixta": varios productos en un solo pago con reparto
/// proporcional por precio normal y posibilidad de fijar montos individuales (candado).
class MixedSaleViewModel extends BaseViewModel with NavigatorMixin {
  MixedSaleViewModel(
    this._catalogRepository,
    this._commerceRepository,
    this._batchRepository,
    this._notificationsRepository,
  );

  final CatalogRepository _catalogRepository;
  final CommerceRepository _commerceRepository;
  final BatchRepository _batchRepository;
  final NotificationsRepository _notificationsRepository;

  List<MixedSaleProductRow> _products = const [];
  final Map<String, int> _quantities = {};
  final Map<String, int> _lockedAmounts = {};
  int? _customTotalCup;
  PaymentMethod _paymentMethod = PaymentMethod.cash;
  int _usdRate = 980;
  bool _hasLoaded = false;
  bool _hasError = false;
  RecordedMixedSale? _lastRecorded;

  List<MixedSaleProductRow> get products => _products;
  PaymentMethod get paymentMethod => _paymentMethod;
  int get usdRate => _usdRate;
  bool get hasLoaded => _hasLoaded;
  @override
  bool get hasError => _hasError;
  bool get hasLocks => _lockedAmounts.isNotEmpty;

  int quantityFor(String productId) => _quantities[productId] ?? 0;

  bool isLocked(String productId) => _lockedAmounts.containsKey(productId);

  List<MixedSaleProductRow> get activeProducts =>
      _products.where((p) => quantityFor(p.product.id) > 0).toList();

  int get totalUnits => _quantities.values.fold<int>(0, (sum, q) => sum + q);

  int get normalTotalCup {
    var sum = 0;
    for (final p in _products) {
      sum += quantityFor(p.product.id) * p.product.defaultPriceCup;
    }
    return sum;
  }

  int get effectiveTotalCup => _customTotalCup ?? normalTotalCup;

  int get diffFromNormalCup => effectiveTotalCup - normalTotalCup;

  bool get canSave =>
      totalUnits > 0 && effectiveTotalCup > 0 && !busy('mixed_sale_save');

  /// Reparto del total en CUP por `productId`, respetando los montos fijados con candado.
  Map<String, int> get splitAmounts {
    final active = activeProducts;
    if (active.isEmpty) return const {};

    final total = effectiveTotalCup;
    var lockedSum = 0;
    final free = <MixedSaleProductRow>[];
    for (final row in active) {
      final pid = row.product.id;
      if (_lockedAmounts.containsKey(pid)) {
        lockedSum += _lockedAmounts[pid]!;
      } else {
        free.add(row);
      }
    }

    final freeNormalSum = free.fold<int>(
      0,
      (sum, r) => sum + (quantityFor(r.product.id) * r.product.defaultPriceCup),
    );
    final remaining = (total - lockedSum).clamp(0, 1 << 30);

    final result = <String, int>{};
    for (final row in active) {
      final pid = row.product.id;
      if (_lockedAmounts.containsKey(pid)) {
        result[pid] = _lockedAmounts[pid]!;
      } else if (freeNormalSum > 0) {
        final weight = quantityFor(pid) * row.product.defaultPriceCup;
        result[pid] = (remaining * weight / freeNormalSum).round();
      } else {
        result[pid] = free.isNotEmpty ? (remaining / free.length).round() : 0;
      }
    }

    if (free.isNotEmpty) {
      final sumSoFar = result.values.fold<int>(0, (a, b) => a + b);
      final diff = total - sumSoFar;
      final lastFreeId = free.last.product.id;
      result[lastFreeId] = (result[lastFreeId]! + diff).clamp(0, 1 << 30);
    }

    return result;
  }

  Future<void> init() => load();

  Future<void> load() async {
    _hasError = false;
    try {
      final allProducts = await runBusyFuture(
        _catalogRepository.getProductsWithHomeStock(),
        busyObject: 'mixed_sale_load',
      );
      final rate = await _catalogRepository.getLatestUsdRate();
      _usdRate = rate?.rateCupPerUsd ?? 980;

      final allBatches = await _batchRepository.getAllBatches();
      final completedIds = allBatches
          .where((b) => b.status.name == 'completed')
          .map((b) => b.productId)
          .toSet();

      _products = allProducts
          .where(
            (p) => completedIds.contains(p.product.id) || p.availableAtHome > 0,
          )
          .map(
            (p) => MixedSaleProductRow(
              product: p.product,
              availableAtHome: p.availableAtHome,
            ),
          )
          .toList();

      // Preseleccionar hasta 2 productos con stock si el carrito está vacío.
      if (_quantities.isEmpty && _products.isNotEmpty) {
        var seeded = 0;
        for (final row in _products) {
          if (row.availableAtHome <= 0) continue;
          _quantities[row.product.id] = row.availableAtHome >= 2 ? 2 : 1;
          seeded++;
          if (seeded >= 2) break;
        }
      }
      _hasLoaded = true;
      notifyListeners();
    } catch (_) {
      _hasError = true;
      notifyListeners();
    }
  }

  void setQuantity(String productId, int next) {
    final safe = next.clamp(0, 9999);
    if (safe == 0) {
      _quantities.remove(productId);
      _lockedAmounts.remove(productId);
    } else {
      _quantities[productId] = safe;
    }
    notifyListeners();
  }

  void setTotalCup(int entered) {
    _customTotalCup = entered.clamp(0, 9999999);
    notifyListeners();
  }

  void lockLineAmount(String productId, int amountCup) {
    _lockedAmounts[productId] = amountCup.clamp(0, 9999999);
    final lockedSum = _lockedAmounts.values.fold<int>(0, (a, b) => a + b);
    final allActiveLocked = activeProducts.every(
      (p) => _lockedAmounts.containsKey(p.product.id),
    );
    if (allActiveLocked || lockedSum > effectiveTotalCup) {
      _customTotalCup = lockedSum;
    }
    notifyListeners();
  }

  void clearLocks() {
    _lockedAmounts.clear();
    notifyListeners();
  }

  void setPaymentMethod(PaymentMethod method) {
    if (_paymentMethod == method) return;
    _paymentMethod = method;
    notifyListeners();
  }

  Future<RecordedMixedSale?> saveMixedSale() async {
    if (!canSave) return null;
    final splits = splitAmounts;
    final lines = <MixedSaleLineDraft>[
      for (final row in activeProducts)
        MixedSaleLineDraft(
          productId: row.product.id,
          units: quantityFor(row.product.id),
          amountCup: splits[row.product.id] ?? 0,
        ),
    ];

    final recorded = await runBusyFuture(
      _commerceRepository.recordMixedSale(
        MixedSaleDraft(lines: lines, paymentMethod: _paymentMethod),
      ),
      busyObject: 'mixed_sale_save',
    );
    _lastRecorded = recorded;
    await _notificationsRepository.playSound(BakerySound.cashRegister);
    navigationService.back();
    return recorded;
  }

  Future<void> undoLastMixedSale() async {
    final recorded = _lastRecorded;
    if (recorded == null) return;
    _lastRecorded = null;
    await _commerceRepository.undoMixedSale(recorded);
    await _notificationsRepository.playSound(BakerySound.undoWhoosh);
  }

  void close() => navigationService.back();
}
