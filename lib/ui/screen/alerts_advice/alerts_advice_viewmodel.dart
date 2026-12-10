import 'dart:async';

import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/dashboard/models.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/commerce/repositories.dart';
import 'package:recetas/domain/repository/dashboard/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de S11 Avisos y consejos agrupados por urgencia.
class AlertsAdviceViewModel extends BaseViewModel with NavigatorMixin {
  AlertsAdviceViewModel(
    this._dashboardRepository,
    this._batchRepository,
    this._commerceRepository,
    this._catalogRepository,
  ) {
    _subs.add(_batchRepository.watchChanges.listen((_) => unawaited(load())));
    _subs.add(
      _commerceRepository.watchChanges.listen((_) => unawaited(load())),
    );
    _subs.add(_catalogRepository.watchChanges.listen((_) => unawaited(load())));
  }

  final DashboardRepository _dashboardRepository;
  final BatchRepository _batchRepository;
  final CommerceRepository _commerceRepository;
  final CatalogRepository _catalogRepository;

  final List<StreamSubscription<void>> _subs = [];
  DashboardSnapshot? _snapshot;
  bool _hasError = false;

  bool get hasLoaded => _snapshot != null;
  @override
  bool get hasError => _hasError;

  List<DashboardAlert> get allAlerts => _snapshot?.alerts ?? const [];

  List<DashboardAlert> get todayAlerts =>
      allAlerts.where((a) => a.group == DashboardAlertGroup.today).toList();

  List<DashboardAlert> get tipAlerts =>
      allAlerts.where((a) => a.group == DashboardAlertGroup.tips).toList();

  List<DashboardAlert> get priceAlerts =>
      allAlerts.where((a) => a.group == DashboardAlertGroup.prices).toList();

  List<DashboardAlert> get shoppingAlerts =>
      allAlerts.where((a) => a.group == DashboardAlertGroup.shopping).toList();

  int get totalCount => allAlerts.length;

  Future<void> init() => load();

  Future<void> load() async {
    _hasError = false;
    notifyListeners();
    try {
      final snap = await runBusyFuture(
        _dashboardRepository.loadSnapshot(DashboardPeriod.week),
      );
      _snapshot = snap;
      notifyListeners();
    } catch (_) {
      _hasError = true;
      notifyListeners();
    }
  }

  Future<void> dismissAlert(String key) async {
    await _dashboardRepository.dismissAlert(key);
    await load();
  }

  void openAlert(DashboardAlert alert) {
    switch (alert.actionKind) {
      case DashboardAlertAction.reviewBatch:
        if (alert.targetBatchId != null) {
          navigationService.navigateToQualityCheckView(
            batchId: alert.targetBatchId!,
          );
        }
      case DashboardAlertAction.settlePlace:
        navigationService.navigateToSettlementView(
          initialSellingPointId: alert.targetSellingPointId,
        );
      case DashboardAlertAction.openCalculator:
        navigationService.navigateToPriceCalculatorView(
          initialProductId: alert.targetProductId,
        );
      case DashboardAlertAction.deliverPlace:
        navigationService.navigateToDeliverView(
          initialSellingPointId: alert.targetSellingPointId,
          prefillProductId: alert.targetProductId,
          prefillUnits: alert.suggestedUnits,
        );
      case DashboardAlertAction.openPurchase:
        navigationService.navigateToQuickPurchaseView(
          initialSupplyId: alert.targetSupplyId,
        );
      case DashboardAlertAction.openShoppingList:
        navigationService.navigateToShoppingListView();
    }
  }

  void goBack() => navigationService.back();

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    super.dispose();
  }
}
