import 'package:recetas/domain/model/batch/batch_models.dart';
import 'package:recetas/domain/model/catalog/models.dart';

/// Línea editable de ingrediente durante la preparación de una tanda (S22).
class DraftIngredientLine {
  const DraftIngredientLine({
    this.supplyId,
    required this.supplyName,
    required this.baseQuantity,
    required this.unit,
    String? buyUnit,
    this.conversionFactorToBuyUnit = 1.0,
    required this.defaultPriceCup,
    required this.unitPriceCup,
  }) : buyUnit = buyUnit ?? unit;

  final String? supplyId;
  final String supplyName;
  final double baseQuantity;
  final String unit;
  final String buyUnit;
  final double conversionFactorToBuyUnit;
  final int defaultPriceCup;
  final int unitPriceCup;

  double scaledQuantity(double multiplier) => baseQuantity * multiplier;

  double quantityInBuyUnit(double multiplier) =>
      scaledQuantity(multiplier) * conversionFactorToBuyUnit;

  int costForMultiplier(double multiplier) =>
      (quantityInBuyUnit(multiplier) * unitPriceCup).round();

  DraftIngredientLine copyWith({int? unitPriceCup, double? baseQuantity}) {
    return DraftIngredientLine(
      supplyId: supplyId,
      supplyName: supplyName,
      baseQuantity: baseQuantity ?? this.baseQuantity,
      unit: unit,
      buyUnit: buyUnit,
      conversionFactorToBuyUnit: conversionFactorToBuyUnit,
      defaultPriceCup: defaultPriceCup,
      unitPriceCup: unitPriceCup ?? this.unitPriceCup,
    );
  }
}

/// Borrador completo que viaja de S21 -> S22 -> S23 antes de iniciar el horno.
class NewBatchDraft {
  const NewBatchDraft({
    required this.productId,
    required this.productName,
    required this.versionId,
    required this.versionCode,
    required this.versionTitle,
    required this.batchNumber,
    this.multiplier = 1.0,
    required this.baseYield,
    required this.expectedUnits,
    required this.ingredients,
    required this.stages,
    this.extraCosts = const [],
  });

  final String productId;
  final String productName;
  final String versionId;
  final String versionCode;
  final String versionTitle;
  final int batchNumber;
  final double multiplier;
  final int baseYield;
  final int expectedUnits;
  final List<DraftIngredientLine> ingredients;
  final List<RecipeStage> stages;
  final List<BatchExtraCost> extraCosts;

  int get ingredientsCostCup => ingredients.fold<int>(
    0,
    (sum, item) => sum + item.costForMultiplier(multiplier),
  );

  int get extrasCostCup =>
      extraCosts.fold<int>(0, (sum, item) => sum + item.amountCup);

  int get totalCostCup => ingredientsCostCup + extrasCostCup;

  int get estimatedUnitCostCup =>
      expectedUnits > 0 ? (totalCostCup / expectedUnits).round() : 0;

  NewBatchDraft copyWith({
    double? multiplier,
    int? expectedUnits,
    List<DraftIngredientLine>? ingredients,
    List<RecipeStage>? stages,
    List<BatchExtraCost>? extraCosts,
  }) {
    return NewBatchDraft(
      productId: productId,
      productName: productName,
      versionId: versionId,
      versionCode: versionCode,
      versionTitle: versionTitle,
      batchNumber: batchNumber,
      multiplier: multiplier ?? this.multiplier,
      baseYield: baseYield,
      expectedUnits: expectedUnits ?? this.expectedUnits,
      ingredients: ingredients ?? this.ingredients,
      stages: stages ?? this.stages,
      extraCosts: extraCosts ?? this.extraCosts,
    );
  }
}
