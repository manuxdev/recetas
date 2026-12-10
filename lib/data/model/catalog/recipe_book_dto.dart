import 'package:recetas/data/model/catalog/product_dto.dart';
import 'package:recetas/data/model/catalog/recipe_version_dto.dart';
import 'package:recetas/domain/model/catalog/models.dart';

/// DTO ligero de línea de ingrediente crudo para convertir costos al mapear a dominio.
class RawRecipeIngredientRowDto {
  const RawRecipeIngredientRowDto({
    required this.id,
    required this.supplyId,
    required this.supplyName,
    required this.supplyBuyUnit,
    required this.quantity,
    required this.unit,
    required this.lastPriceCup,
    this.previousPriceCup,
    this.customConversions,
  });

  final String id;
  final String supplyId;
  final String supplyName;
  final String supplyBuyUnit;
  final double quantity;
  final String unit;
  final int lastPriceCup;
  final int? previousPriceCup;
  final Map<String, double>? customConversions;

  int get convertedLineCostCup => SupplyCostMath.lineCostCup(
    quantity: quantity,
    recipeUnit: unit,
    buyUnit: supplyBuyUnit,
    buyUnitPriceCup: lastPriceCup,
    customConversions: customConversions,
  );

  int get convertedPreviousLineCostCup => SupplyCostMath.lineCostCup(
    quantity: quantity,
    recipeUnit: unit,
    buyUnit: supplyBuyUnit,
    buyUnitPriceCup: previousPriceCup ?? lastPriceCup,
    customConversions: customConversions,
  );

  IngredientCostLine toDomain() => IngredientCostLine(
    id: id,
    supplyId: supplyId,
    supplyName: supplyName,
    supplyBuyUnit: supplyBuyUnit,
    quantity: quantity,
    unit: unit,
    supplyUnitPriceCup: lastPriceCup,
    lineCostCup: convertedLineCostCup,
  );
}

/// DTO de resumen de producto para S40 Recetas.
class RecipeBookItemDto {
  const RecipeBookItemDto({
    required this.product,
    this.bestVersionId,
    required this.bestVersionCode,
    required this.bestVersionTitle,
    required this.bestRating,
    required this.versionCount,
    required this.totalBatches,
    required this.bestExpectedYield,
    required this.estimatedExtrasCostCup,
    required this.bestIngredients,
  });

  final ProductDto product;
  final String? bestVersionId;
  final String bestVersionCode;
  final String bestVersionTitle;
  final double bestRating;
  final int versionCount;
  final int totalBatches;
  final int bestExpectedYield;
  final int estimatedExtrasCostCup;
  final List<RawRecipeIngredientRowDto> bestIngredients;

  RecipeBookItem toDomain() {
    var ingTotal = 0;
    for (final line in bestIngredients) {
      ingTotal += line.convertedLineCostCup;
    }
    final batchTotal =
        ingTotal + (bestVersionId == null ? 0 : estimatedExtrasCostCup);
    final unitCost = bestExpectedYield > 0
        ? (batchTotal / bestExpectedYield).round()
        : 0;
    return RecipeBookItem(
      product: product.toDomain(),
      bestVersionId: bestVersionId,
      bestVersionCode: bestVersionCode,
      bestVersionTitle: bestVersionTitle,
      bestRating: bestRating,
      versionCount: versionCount,
      totalBatches: totalBatches,
      todayUnitCostCup: unitCost,
    );
  }
}

class VersionQualityEntryDto {
  const VersionQualityEntryDto({
    required this.batchId,
    required this.batchNumber,
    required this.completedAtMs,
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
  final int completedAtMs;
  final int goodUnits;
  final int defectiveUnits;
  final int rating;
  final List<String> likedTags;
  final List<String> missedTags;
  final String? nextChangeNote;
  final int? voiceDurationSec;
  final bool hasPhoto;

  VersionQualityEntry toDomain() => VersionQualityEntry(
    batchId: batchId,
    batchNumber: batchNumber,
    completedAt: DateTime.fromMillisecondsSinceEpoch(completedAtMs),
    goodUnits: goodUnits,
    defectiveUnits: defectiveUnits,
    rating: rating,
    likedTags: likedTags,
    missedTags: missedTags,
    nextChangeNote: nextChangeNote,
    voiceDurationSec: voiceDurationSec,
    hasPhoto: hasPhoto,
  );
}

class VersionFullStatsDto {
  const VersionFullStatsDto({
    required this.product,
    required this.summary,
    required this.createdAtMs,
    required this.estimatedExtrasCostCup,
    required this.defectivePercent,
    required this.averageSellDays,
    required this.ingredients,
    required this.stages,
    required this.qualityHistory,
  });

  final ProductDto product;
  final RecipeVersionSummaryDto summary;
  final int createdAtMs;
  final int estimatedExtrasCostCup;
  final double defectivePercent;
  final double averageSellDays;
  final List<RawRecipeIngredientRowDto> ingredients;
  final List<RecipeStageDto> stages;
  final List<VersionQualityEntryDto> qualityHistory;

  VersionFullStats toDomain() {
    var todayIngCost = 0;
    var prevIngCost = 0;
    var hasPriceChange = false;
    final risen = <String>[];

    final domainIngredients = <IngredientCostLine>[];
    for (final row in ingredients) {
      final todayLine = row.convertedLineCostCup;
      final prevLine = row.convertedPreviousLineCostCup;
      todayIngCost += todayLine;
      prevIngCost += prevLine;
      if (row.previousPriceCup != null &&
          row.previousPriceCup != row.lastPriceCup) {
        hasPriceChange = true;
        if (row.lastPriceCup > row.previousPriceCup! &&
            !risen.contains(row.supplyName)) {
          risen.add(row.supplyName);
        }
      }
      domainIngredients.add(row.toDomain());
    }

    final batchCost = todayIngCost + estimatedExtrasCostCup;
    final yieldCount = summary.expectedYield;
    final todayUnitCost = yieldCount > 0 ? (batchCost / yieldCount).round() : 0;
    final prevBatchCost = prevIngCost + estimatedExtrasCostCup;
    final prevUnitCost = hasPriceChange && yieldCount > 0
        ? (prevBatchCost / yieldCount).round()
        : null;

    return VersionFullStats(
      product: product.toDomain(),
      summary: summary.toDomain(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMs),
      todayIngredientsCostCup: todayIngCost,
      estimatedExtrasCostCup: estimatedExtrasCostCup,
      todayBatchCostCup: batchCost,
      todayUnitCostCup: todayUnitCost,
      previousUnitCostCup: prevUnitCost,
      risenSupplyNames: risen,
      defectivePercent: defectivePercent,
      averageSellDays: averageSellDays,
      ingredients: domainIngredients,
      stages: stages.map((e) => e.toDomain()).toList(),
      qualityHistory: qualityHistory.map((e) => e.toDomain()).toList(),
    );
  }
}

class ProductDraftDto {
  const ProductDraftDto({
    this.id,
    required this.name,
    this.photoKey,
    required this.unitName,
    required this.shelfLifeDays,
    required this.defaultPriceCup,
  });

  factory ProductDraftDto.fromDomain(ProductDraft draft) => ProductDraftDto(
    id: draft.id,
    name: draft.name,
    photoKey: draft.photoKey,
    unitName: draft.unitName,
    shelfLifeDays: draft.shelfLifeDays,
    defaultPriceCup: draft.defaultPriceCup,
  );

  final String? id;
  final String name;
  final String? photoKey;
  final String unitName;
  final int shelfLifeDays;
  final int defaultPriceCup;
}

class DraftVersionIngredientDto {
  const DraftVersionIngredientDto({
    required this.supplyId,
    required this.quantity,
    required this.unit,
  });

  factory DraftVersionIngredientDto.fromDomain(DraftVersionIngredient d) =>
      DraftVersionIngredientDto(
        supplyId: d.supplyId,
        quantity: d.quantity,
        unit: d.unit,
      );

  final String supplyId;
  final double quantity;
  final String unit;
}

class RecipeVersionDraftDto {
  const RecipeVersionDraftDto({
    this.baseVersionId,
    required this.productId,
    required this.title,
    required this.expectedYield,
    required this.ingredients,
    required this.stages,
  });

  factory RecipeVersionDraftDto.fromDomain(RecipeVersionDraft draft) =>
      RecipeVersionDraftDto(
        baseVersionId: draft.baseVersionId,
        productId: draft.productId,
        title: draft.title,
        expectedYield: draft.expectedYield,
        ingredients: draft.ingredients
            .map(DraftVersionIngredientDto.fromDomain)
            .toList(),
        stages: draft.stages
            .map(
              (s) => RecipeStageDto(
                index: s.index,
                name: s.name,
                temperatureNote: s.temperatureNote,
                minutes: s.minutes,
              ),
            )
            .toList(),
      );

  final String? baseVersionId;
  final String productId;
  final String title;
  final int expectedYield;
  final List<DraftVersionIngredientDto> ingredients;
  final List<RecipeStageDto> stages;
}
