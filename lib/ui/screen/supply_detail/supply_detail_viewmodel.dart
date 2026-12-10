import 'dart:async';

import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de S51 (Detalle de insumo) con historial de precios, usos y equivalencias.
class SupplyDetailViewModel extends BaseViewModel with NavigatorMixin {
  SupplyDetailViewModel(this._catalogRepository) {
    _catalogSub = _catalogRepository.watchChanges.listen((_) => load());
  }

  final CatalogRepository _catalogRepository;
  StreamSubscription<void>? _catalogSub;

  String? _supplyId;
  SupplyDetail? _detail;
  bool _loadFailed = false;

  SupplyDetail? get detail => _detail;
  @override
  bool get hasError => _loadFailed;

  Future<void> init(String supplyId) async {
    _supplyId = supplyId;
    await load();
  }

  Future<void> load() async {
    final id = _supplyId;
    if (id == null) return;
    _loadFailed = false;
    try {
      _detail = await runBusyFuture(
        _catalogRepository.getSupplyDetail(id),
        busyObject: 'supply_detail_load',
      );
    } catch (_) {
      _loadFailed = true;
    }
    notifyListeners();
  }

  void goBack() {
    navigationService.back();
  }

  void openEdit() {
    final id = _supplyId;
    if (id == null) return;
    navigationService.navigateToSupplyEditorView(supplyId: id);
  }

  void openQuickPurchase() {
    final id = _supplyId;
    if (id == null) return;
    navigationService.navigateToQuickPurchaseView(initialSupplyId: id);
  }

  void openProduct(String productId) {
    navigationService.navigateToProductDetailView(productId: productId);
  }

  Future<void> updateMinStock(double nextMin) async {
    final id = _supplyId;
    if (id == null) return;
    final clean = nextMin < 0 ? 0.0 : double.parse(nextMin.toStringAsFixed(2));
    await _catalogRepository.updateSupplyMinStock(
      supplyId: id,
      minStock: clean,
    );
    await load();
  }

  void openStockCount() {
    final id = _supplyId;
    if (id == null) return;
    navigationService.navigateToStockCountView(supplyId: id);
  }

  @override
  void dispose() {
    _catalogSub?.cancel();
    super.dispose();
  }
}
