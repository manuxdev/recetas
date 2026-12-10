import 'package:recetas/data/model/batch/batch_dto.dart';
import 'package:recetas/domain/model/batch/models.dart';

/// Convierte [BatchEventKind] a su identificador en SQLite.
String batchEventKindToRaw(BatchEventKind kind) {
  return switch (kind) {
    BatchEventKind.ingredientDelta => 'ingredient_delta',
    BatchEventKind.burnedLost => 'burned_lost',
    BatchEventKind.extraOvenMin => 'extra_oven_min',
    BatchEventKind.priceOverride => 'price_override',
    BatchEventKind.extraYield => 'extra_yield',
  };
}

/// Convierte el texto de SQLite al enum [BatchEventKind].
BatchEventKind batchEventKindFromRaw(String raw) {
  return switch (raw) {
    'ingredient_delta' => BatchEventKind.ingredientDelta,
    'burned_lost' => BatchEventKind.burnedLost,
    'extra_oven_min' => BatchEventKind.extraOvenMin,
    'price_override' => BatchEventKind.priceOverride,
    'extra_yield' => BatchEventKind.extraYield,
    _ => BatchEventKind.ingredientDelta,
  };
}

class BatchIngredientLineDto {
  const BatchIngredientLineDto({
    required this.id,
    this.supplyId,
    required this.supplyName,
    required this.quantity,
    required this.unit,
    String? buyUnit,
    this.conversionFactorToBuyUnit = 1.0,
    required this.frozenUnitPriceCup,
    required this.lineCostCup,
  }) : buyUnit = buyUnit ?? unit;

  factory BatchIngredientLineDto.fromMap(
    Map<String, Object?> map, {
    String? buyUnit,
    double conversionFactorToBuyUnit = 1.0,
  }) {
    final unit = map['unit']! as String;
    return BatchIngredientLineDto(
      id: map['id']! as String,
      supplyId: map['supply_id'] as String?,
      supplyName: map['supply_name']! as String,
      quantity: (map['quantity']! as num).toDouble(),
      unit: unit,
      buyUnit: buyUnit ?? unit,
      conversionFactorToBuyUnit: conversionFactorToBuyUnit,
      frozenUnitPriceCup: (map['frozen_unit_price_cup']! as num).toInt(),
      lineCostCup: (map['line_cost_cup']! as num).toInt(),
    );
  }

  final String id;
  final String? supplyId;
  final String supplyName;
  final double quantity;
  final String unit;
  final String buyUnit;
  final double conversionFactorToBuyUnit;
  final int frozenUnitPriceCup;
  final int lineCostCup;

  BatchIngredientLine toDomain() {
    return BatchIngredientLine(
      id: id,
      supplyId: supplyId,
      supplyName: supplyName,
      quantity: quantity,
      unit: unit,
      buyUnit: buyUnit,
      conversionFactorToBuyUnit: conversionFactorToBuyUnit,
      frozenUnitPriceCup: frozenUnitPriceCup,
      lineCostCup: lineCostCup,
    );
  }
}

class BatchExtraCostDto {
  const BatchExtraCostDto({
    required this.id,
    required this.label,
    required this.amountCup,
  });

  factory BatchExtraCostDto.fromMap(Map<String, Object?> map) {
    return BatchExtraCostDto(
      id: map['id']! as String,
      label: map['label']! as String,
      amountCup: (map['amount_cup']! as num).toInt(),
    );
  }

  final String id;
  final String label;
  final int amountCup;

  BatchExtraCost toDomain() {
    return BatchExtraCost(id: id, label: label, amountCup: amountCup);
  }
}

class BatchEventDto {
  const BatchEventDto({
    required this.id,
    required this.kindRaw,
    this.supplyId,
    this.supplyName,
    this.unit,
    required this.deltaValue,
    this.baseValue,
    required this.costDeltaCup,
    required this.unitsDelta,
    required this.createdAtMs,
  });

  factory BatchEventDto.fromMap(Map<String, Object?> map) {
    return BatchEventDto(
      id: map['id']! as String,
      kindRaw: map['kind']! as String,
      supplyId: map['supply_id'] as String?,
      supplyName: map['supply_name'] as String?,
      unit: map['unit'] as String?,
      deltaValue: (map['delta_value']! as num).toDouble(),
      baseValue: (map['base_value'] as num?)?.toDouble(),
      costDeltaCup: (map['cost_delta_cup']! as num).toInt(),
      unitsDelta: (map['units_delta']! as num).toInt(),
      createdAtMs: (map['created_at']! as num).toInt(),
    );
  }

  final String id;
  final String kindRaw;
  final String? supplyId;
  final String? supplyName;
  final String? unit;
  final double deltaValue;
  final double? baseValue;
  final int costDeltaCup;
  final int unitsDelta;
  final int createdAtMs;

  BatchEvent toDomain() {
    return BatchEvent(
      id: id,
      kind: batchEventKindFromRaw(kindRaw),
      supplyId: supplyId,
      supplyName: supplyName,
      unit: unit,
      deltaValue: deltaValue,
      baseValue: baseValue,
      costDeltaCup: costDeltaCup,
      unitsDelta: unitsDelta,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMs),
    );
  }
}

class BatchEventDraftDto {
  const BatchEventDraftDto({
    required this.kindRaw,
    this.supplyId,
    this.supplyName,
    this.unit,
    required this.deltaValue,
    this.baseValue,
    required this.costDeltaCup,
    required this.unitsDelta,
  });

  factory BatchEventDraftDto.fromDomain(BatchEventDraft draft) {
    return BatchEventDraftDto(
      kindRaw: batchEventKindToRaw(draft.kind),
      supplyId: draft.supplyId,
      supplyName: draft.supplyName,
      unit: draft.unit,
      deltaValue: draft.deltaValue,
      baseValue: draft.baseValue,
      costDeltaCup: draft.costDeltaCup,
      unitsDelta: draft.unitsDelta,
    );
  }

  final String kindRaw;
  final String? supplyId;
  final String? supplyName;
  final String? unit;
  final double deltaValue;
  final double? baseValue;
  final int costDeltaCup;
  final int unitsDelta;
}

class BatchMovementDto {
  const BatchMovementDto({
    required this.id,
    this.saleGroupId,
    required this.kind,
    required this.title,
    required this.subtitle,
    this.amountCup,
    required this.units,
    required this.timestampMs,
  });

  final String id;
  final String? saleGroupId;
  final BatchMovementKind kind;
  final String title;
  final String subtitle;
  final int? amountCup;
  final int units;
  final int timestampMs;

  BatchMovement toDomain() {
    return BatchMovement(
      id: id,
      saleGroupId: saleGroupId,
      kind: kind,
      title: title,
      subtitle: subtitle,
      amountCup: amountCup,
      units: units,
      timestamp: DateTime.fromMillisecondsSinceEpoch(timestampMs),
    );
  }
}

class BatchDetailDto {
  const BatchDetailDto({
    required this.batch,
    required this.productDefaultPriceCup,
    required this.baseRecipeTotalCostCup,
    required this.baseExpectedUnits,
    required this.unitsInPlaces,
    required this.ingredients,
    required this.extraCosts,
    required this.events,
    required this.movements,
  });

  final BatchDto batch;
  final int productDefaultPriceCup;
  final int baseRecipeTotalCostCup;
  final int baseExpectedUnits;
  final int unitsInPlaces;
  final List<BatchIngredientLineDto> ingredients;
  final List<BatchExtraCostDto> extraCosts;
  final List<BatchEventDto> events;
  final List<BatchMovementDto> movements;

  BatchDetail toDomain() {
    return BatchDetail(
      batch: batch.toDomain(),
      productDefaultPriceCup: productDefaultPriceCup,
      baseRecipeTotalCostCup: baseRecipeTotalCostCup,
      baseExpectedUnits: baseExpectedUnits,
      unitsInPlaces: unitsInPlaces,
      ingredients: ingredients.map((e) => e.toDomain()).toList(),
      extraCosts: extraCosts.map((e) => e.toDomain()).toList(),
      events: events.map((e) => e.toDomain()).toList(),
      movements: movements.map((e) => e.toDomain()).toList(),
    );
  }
}
