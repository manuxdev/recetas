import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/commerce/models.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:recetas/domain/repository/commerce/repositories.dart';
import 'package:recetas/domain/repository/device/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de Cuadre (S64) para contar vendidas/perdidas y registrar el cobro.
class SettlementViewModel extends BaseViewModel with NavigatorMixin {
  SettlementViewModel(this._commerceRepository, this._notificationsRepository);

  final CommerceRepository _commerceRepository;
  final NotificationsRepository _notificationsRepository;

  List<SellingPointSummary> _places = const [];
  String? _selectedPlaceId;
  SettlementContext? _context;
  final Map<String, int> _soldCounts = {};
  final Map<String, int> _lostCounts = {};
  int _receivedAmountCup = 0;
  bool _receivedManuallyEdited = false;

  List<SellingPointSummary> get places => _places;
  String? get selectedPlaceId => _selectedPlaceId;
  SettlementContext? get contextData => _context;
  int get receivedAmountCup => _receivedAmountCup;

  int soldFor(String productId) => _soldCounts[productId] ?? 0;
  int lostFor(String productId) => _lostCounts[productId] ?? 0;

  int leftFor(OpenPlaceProductGroup group) {
    final rem =
        group.unitsThere - soldFor(group.productId) - lostFor(group.productId);
    return rem < 0 ? 0 : rem;
  }

  int get totalRemainingThere {
    final ctx = _context;
    if (ctx == null) return 0;
    return ctx.products.fold<int>(0, (sum, g) => sum + leftFor(g));
  }

  int get salesExpectedCup {
    final ctx = _context;
    if (ctx == null) return 0;
    return ctx.products.fold<int>(
      0,
      (sum, g) => sum + (soldFor(g.productId) * g.unitPriceCup),
    );
  }

  int get priorOwedCup => _context?.priorOwedCup ?? 0;

  /// Total esperado considerando las unidades vendidas hoy más deuda pendiente previa.
  int get totalExpectedCup => salesExpectedCup + priorOwedCup;

  int get moneyDiffCup => _receivedAmountCup - totalExpectedCup;

  OpenPlaceProductGroup? get primaryRestockProduct {
    final ctx = _context;
    if (ctx == null || ctx.products.isEmpty) return null;
    OpenPlaceProductGroup? best;
    var bestSold = -1;
    for (final g in ctx.products) {
      final s = soldFor(g.productId);
      if (s > bestSold) {
        bestSold = s;
        best = g;
      }
    }
    return best;
  }

  int? get suggestedRestockUnits {
    final group = primaryRestockProduct;
    if (group == null) return null;
    final sold = soldFor(group.productId);
    if (sold <= 0) return null;
    return ((sold + 1) / 5).ceil() * 5;
  }

  Future<void> init({String? initialSellingPointId}) async {
    _places = await runBusyFuture(
      _commerceRepository.getSellingPointsWithSummary(),
      busyObject: 'settle_load',
    );
    if (_places.isNotEmpty) {
      final match = _places
          .where((p) => p.point.id == initialSellingPointId)
          .toList();
      final chosen = match.isNotEmpty
          ? match.first
          : _places.firstWhere(
              (p) => p.unitsThere > 0 || p.amountOwedCup > 0,
              orElse: () => _places.first,
            );
      await selectPlace(chosen.point.id, forceReload: true);
    }
    notifyListeners();
  }

  Future<void> selectPlace(String placeId, {bool forceReload = false}) async {
    if (_selectedPlaceId == placeId && !forceReload) return;
    _selectedPlaceId = placeId;
    _context = await runBusyFuture(
      _commerceRepository.getSettlementContext(placeId),
      busyObject: 'settle_context',
    );
    _soldCounts.clear();
    _lostCounts.clear();
    _receivedManuallyEdited = false;

    final ctx = _context;
    if (ctx != null) {
      for (final g in ctx.products) {
        // Pre-llenar vendidas con 0 si es cobro rápido o todo listo si se prefiere ajustar.
        _soldCounts[g.productId] = g.unitsThere;
        _lostCounts[g.productId] = 0;
      }
      _receivedAmountCup = totalExpectedCup;
    } else {
      _receivedAmountCup = 0;
    }
    notifyListeners();
  }

  void setSold(OpenPlaceProductGroup group, int next) {
    final maxSold = group.unitsThere - lostFor(group.productId);
    _soldCounts[group.productId] = next.clamp(0, maxSold < 0 ? 0 : maxSold);
    if (!_receivedManuallyEdited) {
      _receivedAmountCup = totalExpectedCup;
    }
    notifyListeners();
  }

  void setLost(OpenPlaceProductGroup group, int next) {
    final maxLost = group.unitsThere - soldFor(group.productId);
    _lostCounts[group.productId] = next.clamp(0, maxLost < 0 ? 0 : maxLost);
    notifyListeners();
  }

  void setReceivedAmountCup(int amount) {
    _receivedAmountCup = amount < 0 ? 0 : amount;
    _receivedManuallyEdited = true;
    notifyListeners();
  }

  Future<ClosedSettlementResult?> closeSettlement() async {
    final ctx = _context;
    if (ctx == null) return null;

    final lines = [
      for (final g in ctx.products)
        ProductSettlementInput(
          productId: g.productId,
          unitsSold: soldFor(g.productId),
          unitsLost: lostFor(g.productId),
        ),
    ];

    final result = await runBusyFuture(
      _commerceRepository.closeSettlement(
        CloseSettlementDraft(
          sellingPointId: ctx.point.id,
          lines: lines,
          receivedAmountCup: _receivedAmountCup,
        ),
      ),
      busyObject: 'settle_save',
    );
    await _notificationsRepository.playSound(BakerySound.cashRegister);
    return result;
  }

  Future<void> saveAndRestock() async {
    final ctx = _context;
    final restockProd = primaryRestockProduct;
    final restockCount = suggestedRestockUnits;
    if (ctx == null) return;

    await closeSettlement();
    await navigationService.replaceWithDeliverView(
      initialSellingPointId: ctx.point.id,
      prefillProductId: restockProd?.productId,
      prefillUnits: restockCount,
    );
  }

  Future<void> openDeliverForCurrentPlace() async {
    await navigationService.navigateToDeliverView(
      initialSellingPointId: _selectedPlaceId,
    );
  }

  void close() {
    navigationService.back();
  }
}
