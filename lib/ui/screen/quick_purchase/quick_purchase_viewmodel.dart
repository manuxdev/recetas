import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/device/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de Compré (S53) para registrar compras de insumos y calcular su
/// impacto directo en las recetas.
class QuickPurchaseViewModel extends BaseViewModel with NavigatorMixin {
  QuickPurchaseViewModel(
    this._catalogRepository,
    this._notificationsRepository,
  );

  final CatalogRepository _catalogRepository;
  final NotificationsRepository _notificationsRepository;

  List<Supply> _supplies = const [];
  String? _selectedSupplyId;
  List<String> _queue = const [];
  int _queueIndex = 0;
  double _quantity = 1.0;
  int _totalPaidCup = 500;
  int _usdRate = 980;
  SupplyRecipeImpact? _recipeImpact;
  RecordedSupplyPurchase? _lastSaved;
  bool _showSavedStamp = false;

  List<Supply> get supplies => _supplies;
  String? get selectedSupplyId => _selectedSupplyId;
  double get quantity => _quantity;
  int get totalPaidCup => _totalPaidCup;
  int get usdRate => _usdRate;
  SupplyRecipeImpact? get recipeImpact => _recipeImpact;
  bool get showSavedStamp => _showSavedStamp;

  bool get isQueueMode => _queue.length > 1;
  int get queuePosition => _queueIndex + 1;
  int get queueTotal => _queue.length;
  bool get hasNextInQueue => isQueueMode && _queueIndex + 1 < _queue.length;

  /// Tamaño de paso al tocar − / + según la unidad del insumo.
  double get quantityStep {
    final unit = selectedSupply?.buyUnit.toLowerCase().trim() ?? '';
    if (unit == 'u' || unit == 'g' || unit == 'ml') return 1.0;
    return 0.5;
  }

  /// Stock total proyectado en almacén tras guardar esta compra.
  double get previewNewStock =>
      (selectedSupply?.stockQuantity ?? 0.0) + _quantity;

  Supply? get selectedSupply {
    for (final s in _supplies) {
      if (s.id == _selectedSupplyId) return s;
    }
    return _supplies.isNotEmpty ? _supplies.first : null;
  }

  int get unitPriceCup =>
      _quantity > 0 ? (_totalPaidCup / _quantity).round() : _totalPaidCup;

  int get priceDeltaPct {
    final sup = selectedSupply;
    if (sup == null || sup.lastPriceCup <= 0) return 0;
    return (((unitPriceCup - sup.lastPriceCup) / sup.lastPriceCup) * 100)
        .round();
  }

  Future<void> init({
    String? initialSupplyId,
    List<String>? queuedSupplyIds,
  }) async {
    _queue = queuedSupplyIds ?? const [];
    _queueIndex = 0;
    final firstId = _queue.isNotEmpty ? _queue.first : initialSupplyId;
    await load(initialSupplyId: firstId);
    // Avisa a la guía: los controles ya están montados.
    notifyGuideSegmentReady('quick_purchase');
  }

  Future<void> load({String? initialSupplyId}) async {
    _supplies = await runBusyFuture(
      _catalogRepository.getAllSupplies(),
      busyObject: 'purchase_load',
    );
    final rate = await _catalogRepository.getLatestUsdRate();
    _usdRate = rate?.rateCupPerUsd ?? 980;

    if (_supplies.isNotEmpty) {
      final targetId = initialSupplyId ?? _selectedSupplyId;
      final match = _supplies.where((s) => s.id == targetId).toList();
      final chosen = match.isNotEmpty ? match.first : _supplies.first;
      final changed = _selectedSupplyId != chosen.id;
      _selectedSupplyId = chosen.id;
      if (changed) {
        await _prefillForSupply(chosen);
      } else {
        await _refreshImpact();
      }
    } else {
      _selectedSupplyId = null;
      _recipeImpact = null;
    }
    notifyListeners();
  }

  Future<void> selectSupply(String supplyId) async {
    if (_selectedSupplyId == supplyId) return;
    _selectedSupplyId = supplyId;
    _showSavedStamp = false;
    final sup = selectedSupply;
    if (sup != null) {
      await _prefillForSupply(sup);
    }
    notifyListeners();
  }

  Future<void> _prefillForSupply(Supply supply) async {
    final lastQty = await _catalogRepository.getLastPurchaseQuantity(supply.id);
    _quantity = (lastQty != null && lastQty > 0)
        ? double.parse(lastQty.toStringAsFixed(2))
        : 1.0;
    _totalPaidCup = (_quantity * supply.lastPriceCup).round();
    await _refreshImpact();
  }

  Future<void> setQuantity(double next) async {
    final safe = next < 0.01 ? 0.01 : double.parse(next.toStringAsFixed(2));
    _quantity = safe;
    final sup = selectedSupply;
    if (sup != null && sup.lastPriceCup > 0) {
      _totalPaidCup = (_quantity * sup.lastPriceCup).round();
    }
    _showSavedStamp = false;
    await _refreshImpact();
    notifyListeners();
  }

  Future<void> stepQuantity(int direction) =>
      setQuantity(_quantity + direction * quantityStep);

  Future<bool> advanceQueueOrStay() async {
    if (!hasNextInQueue) return false;
    _queueIndex++;
    final nextId = _queue[_queueIndex];
    _showSavedStamp = false;
    await selectSupply(nextId);
    return true;
  }

  Future<void> setTotalPaidCup(int paid) async {
    _totalPaidCup = paid < 0 ? 0 : paid;
    _showSavedStamp = false;
    await _refreshImpact();
    notifyListeners();
  }

  Future<void> _refreshImpact() async {
    final sup = selectedSupply;
    if (sup == null) {
      _recipeImpact = null;
      return;
    }
    _recipeImpact = await _catalogRepository.getRecipeImpactForSupply(
      supplyId: sup.id,
      newUnitPriceCup: unitPriceCup,
    );
  }

  Future<void> addNewSupply({
    required String name,
    required String buyUnit,
    required int initialPriceCup,
  }) async {
    final created = await runBusyFuture(
      _catalogRepository.createSupply(
        name: name,
        buyUnit: buyUnit,
        initialPriceCup: initialPriceCup,
      ),
      busyObject: 'purchase_create_supply',
    );
    _showSavedStamp = false;
    await load(initialSupplyId: created.id);
  }

  Future<RecordedSupplyPurchase?> savePurchase() async {
    final sup = selectedSupply;
    if (sup == null || _quantity <= 0 || _totalPaidCup <= 0) return null;

    final recorded = await runBusyFuture(
      _catalogRepository.recordSupplyPurchase(
        SupplyPurchaseDraft(
          supplyId: sup.id,
          quantity: _quantity,
          unit: sup.buyUnit,
          totalPaidCup: _totalPaidCup,
        ),
      ),
      busyObject: 'purchase_save',
    );
    _lastSaved = recorded;
    _showSavedStamp = true;
    await _notificationsRepository.playSound(BakerySound.basketBought);
    await load(initialSupplyId: sup.id);
    return recorded;
  }

  Future<void> undoLastPurchase() async {
    final recorded = _lastSaved;
    if (recorded == null) return;
    _lastSaved = null;
    _showSavedStamp = false;
    await runBusyFuture(
      _catalogRepository.undoSupplyPurchase(recorded),
      busyObject: 'purchase_undo',
    );
    await _notificationsRepository.playSound(BakerySound.undoWhoosh);
    await load(initialSupplyId: recorded.updatedSupply.id);
  }

  void close() {
    navigationService.back();
  }
}
