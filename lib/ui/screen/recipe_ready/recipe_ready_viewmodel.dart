import 'dart:math' as math;

import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/device/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/widgets/loading/loading.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de S46 Receta lista · costo y precio sugerido conectado por unidad y tanda.
class RecipeReadyViewModel extends BaseViewModel with NavigatorMixin {
  RecipeReadyViewModel(this._catalogRepository, this._notificationsRepository);

  final CatalogRepository _catalogRepository;
  final NotificationsRepository _notificationsRepository;

  late String _versionId;
  VersionFullStats? _stats;
  int _marginPct = 60;
  int? _customUnitPriceCup;
  bool _showBreakdown = false;
  bool _hasLoaded = false;
  bool _hasError = false;
  AppSaveStatus _saveStatus = AppSaveStatus.idle;

  VersionFullStats? get stats => _stats;
  int get marginPct => _marginPct;
  bool get showBreakdown => _showBreakdown;
  bool get hasLoaded => _hasLoaded;
  @override
  bool get hasError => _hasError;
  AppSaveStatus get saveStatus => _saveStatus;

  int get expectedYield => _stats?.summary.expectedYield ?? 1;
  int get costUnit => _stats?.todayUnitCostCup ?? 0;
  int get costBatch => _stats?.todayBatchCostCup ?? 0;

  static int _roundToFive(int value) => PriceMath.roundToFiveNearest(value);

  int get suggestedUnitPriceCup =>
      _roundToFive((costUnit * (1 + _marginPct / 100)).round());

  int get unitPriceCup => _customUnitPriceCup ?? suggestedUnitPriceCup;
  int get batchPriceCup => unitPriceCup * expectedYield;

  bool get isCustomEdited =>
      _customUnitPriceCup != null &&
      _customUnitPriceCup != suggestedUnitPriceCup;

  int get unitProfitCup => unitPriceCup - costUnit;
  int get batchProfitCup => batchPriceCup - costBatch;
  bool get isLoss => unitProfitCup < 0;

  int get effectiveMarginPct =>
      costUnit > 0 ? ((unitProfitCup * 100) / costUnit).round() : 0;

  int get minSafeUnitPriceCup => PriceMath.roundToFiveCeil(costUnit);

  Future<void> init(String versionId) async {
    _versionId = versionId;
    await load();
  }

  Future<void> load() async {
    _hasError = false;
    try {
      _stats = await runBusyFuture(
        _catalogRepository.getVersionFullStats(_versionId),
      );
      _hasLoaded = true;
      notifyListeners();
    } catch (_) {
      _hasError = true;
      notifyListeners();
    }
  }

  void toggleBreakdown() {
    _showBreakdown = !_showBreakdown;
    notifyListeners();
  }

  void selectMargin(int pct) {
    _marginPct = pct;
    _customUnitPriceCup = null;
    _saveStatus = AppSaveStatus.idle;
    notifyListeners();
  }

  void resetToSuggested() {
    _customUnitPriceCup = null;
    _saveStatus = AppSaveStatus.idle;
    notifyListeners();
  }

  void setCustomUnitPrice(int cup) {
    _customUnitPriceCup = cup.clamp(1, 999999);
    _saveStatus = AppSaveStatus.idle;
    notifyListeners();
  }

  void setCustomBatchPrice(int totalCup) {
    final unit = (totalCup / math.max(1, expectedYield)).round();
    _customUnitPriceCup = unit.clamp(1, 999999);
    _saveStatus = AppSaveStatus.idle;
    notifyListeners();
  }

  Future<void> confirmSellingPrice() async {
    final s = _stats;
    if (s == null) return;
    _saveStatus = AppSaveStatus.saving;
    notifyListeners();
    try {
      await _catalogRepository.updateProductDefaultPrice(
        productId: s.product.id,
        priceCup: unitPriceCup,
      );
      await _notificationsRepository.playSound(BakerySound.batchSaved);
      _saveStatus = AppSaveStatus.done;
      notifyListeners();
      await navigationService.clearStackAndShow(Routes.shellView);
      await navigationService.navigateToProductDetailView(
        productId: s.product.id,
      );
    } catch (_) {
      _saveStatus = AppSaveStatus.error;
      notifyListeners();
    }
  }

  void goBack() => navigationService.back();
}
