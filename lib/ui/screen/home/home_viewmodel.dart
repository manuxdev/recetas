import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:recetas/app/app.router.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/dashboard/models.dart';
import 'package:recetas/domain/model/onboarding/models.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/commerce/repositories.dart';
import 'package:recetas/domain/repository/dashboard/repositories.dart';
import 'package:recetas/domain/repository/onboarding/repositories.dart';
import 'package:recetas/domain/repository/settings/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de Inicio (S10) conectado a [DashboardRepository], [BatchRepository],
/// [SettingsRepository] y [OnboardingRepository].
class HomeViewModel extends BaseViewModel with NavigatorMixin {
  HomeViewModel(
    this._dashboardRepository,
    this._batchRepository,
    this._commerceRepository,
    this._catalogRepository,
    this._onboardingRepository,
    this._settingsRepository,
  ) {
    _batchSub = _batchRepository.watchChanges.listen((_) => load());
    _commerceSub = _commerceRepository.watchChanges.listen((_) => load());
    _catalogSub = _catalogRepository.watchChanges.listen((_) => load());
    _onboardingSub = _onboardingRepository.watch.listen((_) => load());
    _settingsSub = _settingsRepository.watch.listen((_) => load());
    _dashboardSub = _dashboardRepository.watchChanges.listen((_) => load());
  }

  final DashboardRepository _dashboardRepository;
  final BatchRepository _batchRepository;
  final CommerceRepository _commerceRepository;
  final CatalogRepository _catalogRepository;
  final OnboardingRepository _onboardingRepository;
  final SettingsRepository _settingsRepository;

  StreamSubscription<void>? _batchSub;
  StreamSubscription<void>? _commerceSub;
  StreamSubscription<void>? _catalogSub;
  StreamSubscription<OnboardingState>? _onboardingSub;
  StreamSubscription<Object>? _settingsSub;
  StreamSubscription<void>? _dashboardSub;

  DashboardPeriod _period = DashboardPeriod.week;
  DashboardSnapshot? _snapshot;

  DashboardPeriod get period => _period;
  DashboardSnapshot? get snapshot => _snapshot;

  Future<void> init() => load();

  Future<void> load() async {
    _snapshot = await runBusyFuture(
      _dashboardRepository.loadSnapshot(_period),
      busyObject: 'home_load',
    );
    notifyListeners();
    // Dashboard pintado: avisa a la guía (kickoff onboarding o reintento de keys).
    if (_snapshot == null) return;
    final sampleActive = _onboardingRepository.current.isSampleDataActive;
    if (!_snapshot!.hasAnyBatches && !sampleActive) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        final guide = getIt<GuideCoordinator>();
        guide.onHomeReadyForOnboardingTour();
        // Targets ya en árbol (o a punto): desbloquea el wait del segmento.
        notifyGuideSegmentReady('home');
      });
    });
  }

  Future<void> setPeriod(DashboardPeriod next) async {
    if (_period == next) return;
    _period = next;
    notifyListeners();
    await load();
  }

  Future<void> dismissAlert(String alertKey) async {
    await _dashboardRepository.dismissAlert(alertKey);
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

  void openAlerts() {
    navigationService.navigateToAlertsAdviceView();
  }

  void openSettings() {
    navigationService.navigateToSettingsView();
  }

  void openReports() {
    navigationService.navigateToReportsView();
  }

  /// Si aún no hay recetas, abre el editor; si no, el flujo Hornear.
  Future<void> openBakeFlow() async {
    final products = await _catalogRepository.getProductsWithHomeStock();
    if (products.isEmpty) {
      await navigationService.navigateToProductEditorView();
      return;
    }
    await navigationService.navigateToBakeSelectView();
  }

  void openQuickSale() {
    navigationService.navigateToQuickSaleView();
  }

  void openDeliver() {
    navigationService.navigateToDeliverView();
  }

  void openQuickPurchase() {
    navigationService.navigateToQuickPurchaseView();
  }

  void openSettlement({String? sellingPointId}) {
    navigationService.navigateToSettlementView(
      initialSellingPointId: sellingPointId,
    );
  }

  void openPlaces() {
    navigationService.navigateToPlacesView();
  }

  void openOvenTimer() {
    final active = _snapshot?.activeOvenBatch;
    if (active == null) return;
    navigationService.navigateToOvenTimerView(batchId: active.id);
  }

  void openNewRecipe() {
    navigationService.navigateToProductEditorView();
  }

  @override
  void dispose() {
    _batchSub?.cancel();
    _commerceSub?.cancel();
    _catalogSub?.cancel();
    _onboardingSub?.cancel();
    _settingsSub?.cancel();
    _dashboardSub?.cancel();
    super.dispose();
  }
}
