import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de S22 "Ingredientes" (paso 2 de 3): escala cantidades y congela precios.
class BakeIngredientsViewModel extends BaseViewModel with NavigatorMixin {
  BakeIngredientsViewModel(this._catalogRepository);

  final CatalogRepository _catalogRepository;

  late NewBatchDraft _draft;
  int? _previousBatchNumber;
  bool _inheritedStages = false;
  int _usdRate = 980;
  List<BatchStockPreviewLine> _stockPreview = const [];

  NewBatchDraft get draft => _draft;
  int get usdRate => _usdRate;
  List<BatchStockPreviewLine> get stockPreview => _stockPreview;
  List<BatchStockPreviewLine> get shortageLines =>
      _stockPreview.where((e) => e.hasShortage).toList();

  static const List<double> multiplierOptions = [0.5, 1.0, 1.5, 2.0];

  Future<void> init({
    required NewBatchDraft draft,
    int? previousBatchNumber,
    required bool inheritedStages,
  }) async {
    _draft = draft;
    _previousBatchNumber = previousBatchNumber;
    _inheritedStages = inheritedStages;
    final rate = await _catalogRepository.getLatestUsdRate();
    if (rate != null) {
      _usdRate = rate.rateCupPerUsd;
    }
    await _refreshStockPreview();
    notifyListeners();
    // Avisa a la guía: los controles ya están montados.
    notifyGuideSegmentReady('bake_ingredients');
  }

  Future<void> _refreshStockPreview() async {
    _stockPreview = await _catalogRepository.getBatchStockPreview(
      versionId: _draft.versionId,
      multiplier: _draft.multiplier,
    );
  }

  Future<void> setMultiplier(double mult) async {
    if (_draft.multiplier == mult) return;
    final scaledUnits = (_draft.baseYield * mult).round().clamp(1, 9999);
    _draft = _draft.copyWith(multiplier: mult, expectedUnits: scaledUnits);
    await _refreshStockPreview();
    notifyListeners();
  }

  void updateIngredientPrice(int index, int newPrice) {
    if (index < 0 || index >= _draft.ingredients.length) return;
    final list = List<DraftIngredientLine>.from(_draft.ingredients);
    list[index] = list[index].copyWith(unitPriceCup: newPrice);
    _draft = _draft.copyWith(ingredients: list);
    notifyListeners();
  }

  void addOneOffIngredient({required String name, required int totalCostCup}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final list = List<DraftIngredientLine>.from(_draft.ingredients)
      ..add(
        DraftIngredientLine(
          supplyName: trimmed,
          baseQuantity: 1 / _draft.multiplier,
          unit: 'extra',
          defaultPriceCup: totalCostCup,
          unitPriceCup: totalCostCup,
        ),
      );
    _draft = _draft.copyWith(ingredients: list);
    notifyListeners();
  }

  void goBack() => navigationService.back();

  Future<void> continueToOven() async {
    await navigationService.navigateToBakeOvenView(
      draft: _draft,
      previousBatchNumber: _previousBatchNumber,
      inheritedStages: _inheritedStages,
    );
  }
}
