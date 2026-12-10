import 'package:recetas/domain/model/catalog/product.dart';
import 'package:recetas/domain/model/catalog/recipe_version.dart';

/// Tarjeta resumen de un producto en la pestaña Recetas (S40).
class RecipeBookItem {
  const RecipeBookItem({
    required this.product,
    this.bestVersionId,
    required this.bestVersionCode,
    required this.bestVersionTitle,
    required this.bestRating,
    required this.versionCount,
    required this.totalBatches,
    required this.todayUnitCostCup,
  });

  final Product product;
  final String? bestVersionId;
  final String bestVersionCode;
  final String bestVersionTitle;
  final double bestRating;
  final int versionCount;
  final int totalBatches;
  final int todayUnitCostCup;

  int get unitMarginCup => product.defaultPriceCup - todayUnitCostCup;

  bool get isLowMargin =>
      product.defaultPriceCup <= 0 ||
      (unitMarginCup / product.defaultPriceCup) < 0.15;
}

/// Línea de ingrediente con su precio actual y costo convertido para S42 / S46.
class IngredientCostLine {
  const IngredientCostLine({
    required this.id,
    required this.supplyId,
    required this.supplyName,
    required this.supplyBuyUnit,
    required this.quantity,
    required this.unit,
    required this.supplyUnitPriceCup,
    required this.lineCostCup,
  });

  final String id;
  final String supplyId;
  final String supplyName;
  final String supplyBuyUnit;
  final double quantity;
  final String unit;
  final int supplyUnitPriceCup;
  final int lineCostCup;
}

/// Entrada histórica de control de calidad mostrada dentro de S42.
class VersionQualityEntry {
  const VersionQualityEntry({
    required this.batchId,
    required this.batchNumber,
    required this.completedAt,
    required this.goodUnits,
    required this.defectiveUnits,
    required this.rating,
    required this.likedTags,
    required this.missedTags,
    this.nextChangeNote,
    this.voiceDurationSec,
    required this.hasPhoto,
  });

  final String batchId;
  final int batchNumber;
  final DateTime completedAt;
  final int goodUnits;
  final int defectiveUnits;
  final int rating;
  final List<String> likedTags;
  final List<String> missedTags;
  final String? nextChangeNote;
  final int? voiceDurationSec;
  final bool hasPhoto;
}

/// Estadísticas completas de una versión de receta para S42, S44 y S46.
class VersionFullStats {
  const VersionFullStats({
    required this.product,
    required this.summary,
    required this.createdAt,
    required this.todayIngredientsCostCup,
    required this.estimatedExtrasCostCup,
    required this.todayBatchCostCup,
    required this.todayUnitCostCup,
    this.previousUnitCostCup,
    required this.risenSupplyNames,
    required this.defectivePercent,
    required this.averageSellDays,
    required this.ingredients,
    required this.stages,
    required this.qualityHistory,
  });

  final Product product;
  final RecipeVersionSummary summary;
  final DateTime createdAt;
  final int todayIngredientsCostCup;
  final int estimatedExtrasCostCup;
  final int todayBatchCostCup;
  final int todayUnitCostCup;
  final int? previousUnitCostCup;
  final List<String> risenSupplyNames;
  final double defectivePercent;
  final double averageSellDays;
  final List<IngredientCostLine> ingredients;
  final List<RecipeStage> stages;
  final List<VersionQualityEntry> qualityHistory;

  int get costDeltaCup =>
      previousUnitCostCup == null ? 0 : todayUnitCostCup - previousUnitCostCup!;
}

/// Borrador de producto nuevo o editado para S45.
class ProductDraft {
  const ProductDraft({
    this.id,
    required this.name,
    this.photoKey,
    required this.unitName,
    required this.shelfLifeDays,
    required this.defaultPriceCup,
  });

  final String? id;
  final String name;
  final String? photoKey;
  final String unitName;
  final int shelfLifeDays;
  final int defaultPriceCup;
}

/// Ingrediente dentro de un borrador de versión editable (S43).
class DraftVersionIngredient {
  const DraftVersionIngredient({
    required this.supplyId,
    required this.quantity,
    required this.unit,
  });

  final String supplyId;
  final double quantity;
  final String unit;
}

/// Borrador de versión para guardar o clonar (S43 / S26).
class RecipeVersionDraft {
  const RecipeVersionDraft({
    this.baseVersionId,
    required this.productId,
    required this.title,
    required this.expectedYield,
    required this.ingredients,
    required this.stages,
  });

  final String? baseVersionId;
  final String productId;
  final String title;
  final int expectedYield;
  final List<DraftVersionIngredient> ingredients;
  final List<RecipeStage> stages;
}
