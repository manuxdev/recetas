import 'package:recetas/data/model/catalog/supply_dto.dart';
import 'package:recetas/data/model/catalog/warehouse_dtos.dart';
import 'package:recetas/domain/model/catalog/models.dart';

/// DTO de equivalencia de unidad para un insumo.
class SupplyConversionDto {
  const SupplyConversionDto({
    required this.id,
    required this.recipeUnit,
    required this.unitsPerBuyUnit,
  });

  factory SupplyConversionDto.fromMap(Map<String, Object?> map) {
    return SupplyConversionDto(
      id: map['id']! as String,
      recipeUnit: map['recipe_unit']! as String,
      unitsPerBuyUnit: (map['units_per_buy_unit']! as num).toDouble(),
    );
  }

  final String id;
  final String recipeUnit;
  final double unitsPerBuyUnit;

  SupplyConversion toDomain() {
    return SupplyConversion(
      id: id,
      recipeUnit: recipeUnit,
      unitsPerBuyUnit: unitsPerBuyUnit,
    );
  }
}

/// DTO de registro de compra histórica de un insumo.
class SupplyPurchaseRecordDto {
  const SupplyPurchaseRecordDto({
    required this.id,
    required this.quantity,
    required this.unit,
    required this.totalPaidCup,
    required this.unitPriceCup,
    required this.purchasedAtMs,
  });

  factory SupplyPurchaseRecordDto.fromMap(Map<String, Object?> map) {
    return SupplyPurchaseRecordDto(
      id: map['id']! as String,
      quantity: (map['quantity']! as num).toDouble(),
      unit: map['unit']! as String,
      totalPaidCup: (map['total_paid_cup']! as num).toInt(),
      unitPriceCup: (map['unit_price_cup']! as num).toInt(),
      purchasedAtMs: (map['purchased_at']! as num).toInt(),
    );
  }

  final String id;
  final double quantity;
  final String unit;
  final int totalPaidCup;
  final int unitPriceCup;
  final int purchasedAtMs;

  SupplyPurchaseRecord toDomain() {
    return SupplyPurchaseRecord(
      id: id,
      quantity: quantity,
      unit: unit,
      totalPaidCup: totalPaidCup,
      unitPriceCup: unitPriceCup,
      purchasedAt: DateTime.fromMillisecondsSinceEpoch(purchasedAtMs),
    );
  }
}

/// DTO de uso de insumo en una versión de receta.
class SupplyRecipeUsageDto {
  const SupplyRecipeUsageDto({
    required this.productId,
    required this.productName,
    required this.versionId,
    required this.versionCode,
    required this.quantity,
    required this.unit,
    required this.lineCostCup,
  });

  final String productId;
  final String productName;
  final String versionId;
  final String versionCode;
  final double quantity;
  final String unit;
  final int lineCostCup;

  SupplyRecipeUsage toDomain() {
    return SupplyRecipeUsage(
      productId: productId,
      productName: productName,
      versionId: versionId,
      versionCode: versionCode,
      quantity: quantity,
      unit: unit,
      lineCostCup: lineCostCup,
    );
  }
}

/// DTO de detalle completo de un insumo para S51.
class SupplyDetailDto {
  const SupplyDetailDto({
    required this.supply,
    required this.usdRate,
    required this.purchases,
    required this.usedInRecipes,
    required this.conversions,
    this.movements = const [],
    this.batchCapacities = const [],
  });

  final SupplyDto supply;
  final int usdRate;
  final List<SupplyPurchaseRecordDto> purchases;
  final List<SupplyRecipeUsageDto> usedInRecipes;
  final List<SupplyConversionDto> conversions;
  final List<SupplyMovementDto> movements;
  final List<SupplyBatchCapacityDto> batchCapacities;

  SupplyDetail toDomain() {
    return SupplyDetail(
      supply: supply.toDomain(),
      usdRate: usdRate,
      purchases: purchases.map((e) => e.toDomain()).toList(),
      usedInRecipes: usedInRecipes.map((e) => e.toDomain()).toList(),
      conversions: conversions.map((e) => e.toDomain()).toList(),
      movements: movements.map((e) => e.toDomain()).toList(),
      batchCapacities: batchCapacities.map((e) => e.toDomain()).toList(),
    );
  }
}

/// DTO de línea borrador de equivalencia al guardar un insumo.
class SupplyConversionDraftDto {
  const SupplyConversionDraftDto({
    required this.recipeUnit,
    required this.unitsPerBuyUnit,
  });

  factory SupplyConversionDraftDto.fromDomain(SupplyConversionDraft draft) {
    return SupplyConversionDraftDto(
      recipeUnit: draft.recipeUnit,
      unitsPerBuyUnit: draft.unitsPerBuyUnit,
    );
  }

  final String recipeUnit;
  final double unitsPerBuyUnit;
}

/// DTO de entrada para crear o actualizar un insumo con equivalencias (S52).
class SupplyDraftDto {
  const SupplyDraftDto({
    this.id,
    required this.name,
    required this.buyUnit,
    required this.priceCup,
    required this.conversions,
    this.minStock,
  });

  factory SupplyDraftDto.fromDomain(SupplyDraft draft) {
    return SupplyDraftDto(
      id: draft.id,
      name: draft.name,
      buyUnit: draft.buyUnit,
      priceCup: draft.priceCup,
      conversions: draft.conversions
          .map(SupplyConversionDraftDto.fromDomain)
          .toList(),
      minStock: draft.minStock,
    );
  }

  final String? id;
  final String name;
  final String buyUnit;
  final int priceCup;
  final List<SupplyConversionDraftDto> conversions;
  final double? minStock;
}
