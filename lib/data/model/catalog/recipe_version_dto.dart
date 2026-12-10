import 'package:recetas/data/model/catalog/product_dto.dart';
import 'package:recetas/domain/model/catalog/models.dart';

class RecipeIngredientDto {
  const RecipeIngredientDto({
    required this.id,
    required this.supplyId,
    required this.supplyName,
    required this.buyUnit,
    this.conversionFactorToBuyUnit = 1.0,
    required this.quantity,
    required this.unit,
    required this.lastPriceCup,
  });

  factory RecipeIngredientDto.fromMap(
    Map<String, Object?> map, {
    double conversionFactorToBuyUnit = 1.0,
  }) {
    final unit = map['unit']! as String;
    return RecipeIngredientDto(
      id: map['id']! as String,
      supplyId: map['supply_id']! as String,
      supplyName: map['supply_name']! as String,
      buyUnit: (map['buy_unit'] as String?) ?? unit,
      conversionFactorToBuyUnit: conversionFactorToBuyUnit,
      quantity: (map['quantity']! as num).toDouble(),
      unit: unit,
      lastPriceCup: (map['last_price_cup']! as num).toInt(),
    );
  }

  final String id;
  final String supplyId;
  final String supplyName;
  final String buyUnit;
  final double conversionFactorToBuyUnit;
  final double quantity;
  final String unit;
  final int lastPriceCup;

  RecipeIngredient toDomain() {
    return RecipeIngredient(
      id: id,
      supplyId: supplyId,
      supplyName: supplyName,
      buyUnit: buyUnit,
      conversionFactorToBuyUnit: conversionFactorToBuyUnit,
      quantity: quantity,
      unit: unit,
      lastPriceCup: lastPriceCup,
    );
  }
}

class RecipeStageDto {
  const RecipeStageDto({
    required this.index,
    required this.name,
    required this.temperatureNote,
    required this.minutes,
  });

  factory RecipeStageDto.fromMap(Map<String, Object?> map) {
    return RecipeStageDto(
      index: (map['stage_index']! as num).toInt(),
      name: map['name']! as String,
      temperatureNote: map['temperature_note']! as String,
      minutes: (map['minutes']! as num).toInt(),
    );
  }

  final int index;
  final String name;
  final String temperatureNote;
  final int minutes;

  RecipeStage toDomain() {
    return RecipeStage(
      index: index,
      name: name,
      temperatureNote: temperatureNote,
      minutes: minutes,
    );
  }
}

class RecipeVersionSummaryDto {
  const RecipeVersionSummaryDto({
    required this.id,
    required this.productId,
    required this.code,
    required this.title,
    required this.expectedYield,
    required this.isBest,
    required this.averageRating,
    required this.lastUnitCostCup,
    required this.batchCount,
    this.lastMissedNote,
  });

  final String id;
  final String productId;
  final String code;
  final String title;
  final int expectedYield;
  final bool isBest;
  final double averageRating;
  final int lastUnitCostCup;
  final int batchCount;
  final String? lastMissedNote;

  RecipeVersionSummary toDomain() {
    return RecipeVersionSummary(
      id: id,
      productId: productId,
      code: code,
      title: title,
      expectedYield: expectedYield,
      isBest: isBest,
      averageRating: averageRating,
      lastUnitCostCup: lastUnitCostCup,
      batchCount: batchCount,
      lastMissedNote: lastMissedNote,
    );
  }
}

class RecipeVersionDetailDto {
  const RecipeVersionDetailDto({
    required this.product,
    required this.summary,
    required this.ingredients,
    required this.stages,
    required this.nextBatchNumber,
    this.previousBatchNumber,
    required this.inheritedStagesFromPreviousBatch,
  });

  final ProductDto product;
  final RecipeVersionSummaryDto summary;
  final List<RecipeIngredientDto> ingredients;
  final List<RecipeStageDto> stages;
  final int nextBatchNumber;
  final int? previousBatchNumber;
  final bool inheritedStagesFromPreviousBatch;

  RecipeVersionDetail toDomain() {
    return RecipeVersionDetail(
      product: product.toDomain(),
      summary: summary.toDomain(),
      ingredients: ingredients.map((e) => e.toDomain()).toList(),
      stages: stages.map((e) => e.toDomain()).toList(),
      nextBatchNumber: nextBatchNumber,
      previousBatchNumber: previousBatchNumber,
      inheritedStagesFromPreviousBatch: inheritedStagesFromPreviousBatch,
    );
  }
}
