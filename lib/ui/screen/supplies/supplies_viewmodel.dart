import 'dart:async';

import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/model/onboarding/models.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/onboarding/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:stacked/stacked.dart';

enum SupplySortOrder { priceUp, recent, alpha }

enum SuppliesTabMode { prices, warehouse }

/// ViewModel de la pestaña Insumos (S50) con vista de Precios y Almacén,
/// ordenamiento y accesos a S51, S53 y S54.
class SuppliesViewModel extends BaseViewModel with NavigatorMixin {
  SuppliesViewModel(
    this._catalogRepository,
    this._batchRepository,
    this._onboardingRepository,
  ) {
    _catalogSub = _catalogRepository.watchChanges.listen((_) => load());
    _batchSub = _batchRepository.watchChanges.listen((_) => load());
    _onboardingSub = _onboardingRepository.watch.listen((_) => load());
  }

  final CatalogRepository _catalogRepository;
  final BatchRepository _batchRepository;
  final OnboardingRepository _onboardingRepository;

  StreamSubscription<void>? _catalogSub;
  StreamSubscription<void>? _batchSub;
  StreamSubscription<OnboardingState>? _onboardingSub;

  List<Supply> _supplies = const [];
  Map<String, List<SupplyBatchCapacity>> _capacitiesBySupply = const {};
  SuppliesTabMode _tabMode = SuppliesTabMode.prices;
  SupplySortOrder _sortOrder = SupplySortOrder.priceUp;
  int _usdRate = 980;

  SuppliesTabMode get tabMode => _tabMode;
  SupplySortOrder get sortOrder => _sortOrder;
  int get usdRate => _usdRate;
  bool get hasSupplies => _supplies.isNotEmpty;
  int get lowStockCount => _supplies.where((s) => s.isLowStock).length;

  /// Insumos actualmente por debajo o en su mínimo configurado.
  List<Supply> get lowStockSupplies =>
      _supplies.where((s) => s.isLowStock).toList();

  /// Capacidad principal (receta más usada) para mostrar en cada fila de S50.
  SupplyBatchCapacity? primaryCapacityFor(String supplyId) {
    final list = _capacitiesBySupply[supplyId];
    if (list == null || list.isEmpty) return null;
    return list.first;
  }

  /// Cuello de botella en tandas del producto principal para el banner rosa de S50.
  ({String productName, int batches})? get bottleneckForMainProduct {
    final byProduct = <String, ({String name, int minBatches})>{};
    for (final list in _capacitiesBySupply.values) {
      for (final cap in list) {
        final prev = byProduct[cap.productId];
        if (prev == null || cap.estimatedBatches < prev.minBatches) {
          byProduct[cap.productId] = (
            name: cap.productName,
            minBatches: prev == null
                ? cap.estimatedBatches
                : (cap.estimatedBatches < prev.minBatches
                      ? cap.estimatedBatches
                      : prev.minBatches),
          );
        }
      }
    }
    if (byProduct.isEmpty) return null;
    // Priorizar el producto con menor cantidad de tandas posibles o el primero activo.
    final entries = byProduct.values.toList()
      ..sort((a, b) => a.minBatches.compareTo(b.minBatches));
    final first = entries.first;
    return (productName: first.name, batches: first.minBatches);
  }

  /// Insumos ordenados para la vista Almacén: primero los que están bajo mínimo.
  List<Supply> get warehouseSupplies {
    final copy = List<Supply>.from(_supplies);
    copy.sort((a, b) {
      if (a.isLowStock != b.isLowStock) {
        return a.isLowStock ? -1 : 1;
      }
      if (a.isLowStock && b.isLowStock) {
        final cmp = a.stockRatio.compareTo(b.stockRatio);
        if (cmp != 0) return cmp;
      }
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return copy;
  }

  List<Supply> get sortedSupplies {
    final copy = List<Supply>.from(_supplies);
    switch (_sortOrder) {
      case SupplySortOrder.priceUp:
        copy.sort((a, b) {
          final da = a.priceDeltaPct ?? 0;
          final db = b.priceDeltaPct ?? 0;
          final cmp = db.compareTo(da);
          if (cmp != 0) return cmp;
          return a.name.compareTo(b.name);
        });
      case SupplySortOrder.recent:
        copy.sort((a, b) {
          final ta = a.lastPurchasedAt?.millisecondsSinceEpoch ?? 0;
          final tb = b.lastPurchasedAt?.millisecondsSinceEpoch ?? 0;
          return tb.compareTo(ta);
        });
      case SupplySortOrder.alpha:
        copy.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
    }
    return copy;
  }

  List<Supply> get increasedSupplies =>
      _supplies.where((s) => (s.priceDeltaPct ?? 0) > 0).toList();

  Future<void> init() => load();

  Future<void> load() async {
    _supplies = await runBusyFuture(
      _catalogRepository.getAllSupplies(),
      busyObject: 'supplies_load',
    );
    _capacitiesBySupply = await _catalogRepository
        .getAllSupplyBatchCapacities();
    final rate = await _catalogRepository.getLatestUsdRate();
    _usdRate = rate?.rateCupPerUsd ?? 980;
    notifyListeners();
    notifyGuideSegmentReady('supplies_tab');
  }

  void setTabMode(SuppliesTabMode next) {
    if (_tabMode == next) return;
    _tabMode = next;
    notifyListeners();
  }

  void setSortOrder(SupplySortOrder next) {
    if (_sortOrder == next) return;
    _sortOrder = next;
    notifyListeners();
  }

  Future<void> createSupply({
    required String name,
    required String buyUnit,
    required int initialPriceCup,
  }) async {
    await runBusyFuture(
      _catalogRepository.createSupply(
        name: name,
        buyUnit: buyUnit,
        initialPriceCup: initialPriceCup,
      ),
      busyObject: 'supplies_create',
    );
    await load();
  }

  void openQuickPurchase({String? supplyId}) {
    navigationService.navigateToQuickPurchaseView(initialSupplyId: supplyId);
  }

  void openSupplyDetail(String supplyId) {
    navigationService.navigateToSupplyDetailView(supplyId: supplyId);
  }

  void openSupplyEditor({String? supplyId}) {
    navigationService.navigateToSupplyEditorView(supplyId: supplyId);
  }

  void openShoppingList() {
    navigationService.navigateToShoppingListView();
  }

  @override
  void dispose() {
    _catalogSub?.cancel();
    _batchSub?.cancel();
    _onboardingSub?.cancel();
    super.dispose();
  }
}
