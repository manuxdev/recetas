import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/widgets/loading/loading.dart';
import 'package:stacked/stacked.dart';

/// Modo de cálculo bidireccional en S13 Calculadora de precio.
enum PriceCalcMode { byMarginPct, byFinalPrice }

/// ViewModel de S13 Calculadora de precio por margen o por precio final.
class PriceCalculatorViewModel extends BaseViewModel with NavigatorMixin {
  PriceCalculatorViewModel(this._catalogRepository);

  final CatalogRepository _catalogRepository;

  List<VersionPricingOption> _options = const [];
  VersionPricingOption? _selected;
  PriceCalcMode _mode = PriceCalcMode.byMarginPct;
  int _marginPct = 60;
  int _targetPriceCup = 0;
  bool _hasLoaded = false;
  bool _hasError = false;
  AppSaveStatus _saveStatus = AppSaveStatus.idle;

  List<VersionPricingOption> get options => _options;
  VersionPricingOption? get selected => _selected;
  PriceCalcMode get mode => _mode;
  int get marginPct => _marginPct;
  int get targetPriceCup => _targetPriceCup;
  bool get hasLoaded => _hasLoaded;
  @override
  bool get hasError => _hasError;
  AppSaveStatus get saveStatus => _saveStatus;

  int get sellingPriceCup => _targetPriceCup;

  int get unitProfitCup {
    final opt = _selected;
    if (opt == null) return 0;
    return sellingPriceCup - opt.todayUnitCostCup;
  }

  int get batchProfitCup {
    final opt = _selected;
    if (opt == null) return 0;
    final batchCost = opt.todayBatchCostCup > 0
        ? opt.todayBatchCostCup
        : opt.todayUnitCostCup * opt.expectedYield;
    return (sellingPriceCup * opt.expectedYield) - batchCost;
  }

  bool get isLoss => unitProfitCup < 0;

  static int _roundToFive(int value) => PriceMath.roundToFiveNearest(value);

  Future<void> init({
    String? initialProductId,
    String? initialVersionId,
  }) async {
    await load(
      initialProductId: initialProductId,
      initialVersionId: initialVersionId,
    );
  }

  Future<void> load({
    String? initialProductId,
    String? initialVersionId,
  }) async {
    _hasError = false;
    notifyListeners();
    try {
      final list = await runBusyFuture(
        _catalogRepository.getAllVersionPricingOptions(),
      );
      _options = list;
      if (list.isNotEmpty) {
        VersionPricingOption? picked;
        if (initialVersionId != null) {
          picked = list.cast<VersionPricingOption?>().firstWhere(
            (e) => e?.versionId == initialVersionId,
            orElse: () => null,
          );
        }
        if (picked == null && initialProductId != null) {
          picked = list.cast<VersionPricingOption?>().firstWhere(
            (e) => e?.productId == initialProductId,
            orElse: () => null,
          );
        }
        _applySelected(picked ?? list.first);
      }
      _hasLoaded = true;
      notifyListeners();
    } catch (_) {
      _hasError = true;
      notifyListeners();
    }
  }

  void _applySelected(VersionPricingOption option) {
    _selected = option;
    final cost = option.todayUnitCostCup;
    final initialPrice = option.currentPriceCup > 0
        ? option.currentPriceCup
        : _roundToFive((cost * 1.6).round());
    _targetPriceCup = initialPrice;
    _marginPct = cost > 0 ? (((initialPrice - cost) * 100) / cost).round() : 60;
    _saveStatus = AppSaveStatus.idle;
  }

  void selectOption(VersionPricingOption option) {
    _applySelected(option);
    notifyListeners();
  }

  void setMode(PriceCalcMode mode) {
    if (_mode == mode) return;
    _mode = mode;
    _saveStatus = AppSaveStatus.idle;
    notifyListeners();
  }

  void setMarginPct(int pct) {
    final opt = _selected;
    if (opt == null) return;
    _marginPct = pct.clamp(-50, 500);
    final raw = (opt.todayUnitCostCup * (1 + _marginPct / 100)).round();
    _targetPriceCup = _roundToFive(raw);
    _saveStatus = AppSaveStatus.idle;
    notifyListeners();
  }

  void setTargetPriceCup(int cup) {
    final opt = _selected;
    if (opt == null) return;
    _targetPriceCup = cup.clamp(1, 999999);
    final cost = opt.todayUnitCostCup;
    _marginPct = cost > 0
        ? (((_targetPriceCup - cost) * 100) / cost).round()
        : 100;
    _saveStatus = AppSaveStatus.idle;
    notifyListeners();
  }

  Future<bool> applyAsDefaultPrice() async {
    final opt = _selected;
    if (opt == null || sellingPriceCup <= 0) {
      _saveStatus = AppSaveStatus.error;
      notifyListeners();
      return false;
    }
    _saveStatus = AppSaveStatus.saving;
    notifyListeners();
    try {
      await _catalogRepository.updateProductDefaultPrice(
        productId: opt.productId,
        priceCup: sellingPriceCup,
      );
      _selected = VersionPricingOption(
        versionId: opt.versionId,
        productId: opt.productId,
        productName: opt.productName,
        versionCode: opt.versionCode,
        versionTitle: opt.versionTitle,
        expectedYield: opt.expectedYield,
        currentPriceCup: sellingPriceCup,
        todayUnitCostCup: opt.todayUnitCostCup,
        todayBatchCostCup: opt.todayBatchCostCup,
      );
      _saveStatus = AppSaveStatus.done;
      notifyListeners();
      return true;
    } catch (_) {
      _saveStatus = AppSaveStatus.error;
      notifyListeners();
      return false;
    }
  }

  void goBack() => navigationService.back();
}
