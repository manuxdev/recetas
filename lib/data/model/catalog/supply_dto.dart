import 'package:recetas/domain/model/catalog/models.dart';

/// DTO de insumo con mapeo desde fila SQLite hacia dominio.
class SupplyDto {
  const SupplyDto({
    required this.id,
    required this.name,
    required this.buyUnit,
    required this.lastPriceCup,
    this.previousPriceCup,
    this.lastPurchasedAtMs,
    this.stockQuantity = 0,
    this.minStock = 0,
  });

  factory SupplyDto.fromMap(Map<String, Object?> map) {
    return SupplyDto(
      id: map['id']! as String,
      name: map['name']! as String,
      buyUnit: map['buy_unit']! as String,
      lastPriceCup: (map['last_price_cup']! as num).toInt(),
      previousPriceCup: (map['previous_price_cup'] as num?)?.toInt(),
      lastPurchasedAtMs: (map['last_purchased_at'] as num?)?.toInt(),
      stockQuantity: (map['stock_quantity'] as num?)?.toDouble() ?? 0,
      minStock: (map['min_stock'] as num?)?.toDouble() ?? 0,
    );
  }

  final String id;
  final String name;
  final String buyUnit;
  final int lastPriceCup;
  final int? previousPriceCup;
  final int? lastPurchasedAtMs;
  final double stockQuantity;
  final double minStock;

  Supply toDomain() {
    return Supply(
      id: id,
      name: name,
      buyUnit: buyUnit,
      lastPriceCup: lastPriceCup,
      previousPriceCup: previousPriceCup,
      lastPurchasedAt: lastPurchasedAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(lastPurchasedAtMs!)
          : null,
      stockQuantity: stockQuantity,
      minStock: minStock,
    );
  }
}

/// DTO de tasa USD con mapeo desde SQLite hacia dominio.
class ExchangeRateDto {
  const ExchangeRateDto({
    required this.id,
    required this.rateCupPerUsd,
    required this.recordedAtMs,
  });

  factory ExchangeRateDto.fromMap(Map<String, Object?> map) {
    return ExchangeRateDto(
      id: map['id']! as String,
      rateCupPerUsd: (map['rate_cup_per_usd']! as num).toInt(),
      recordedAtMs: (map['recorded_at']! as num).toInt(),
    );
  }

  final String id;
  final int rateCupPerUsd;
  final int recordedAtMs;

  ExchangeRate toDomain() {
    return ExchangeRate(
      id: id,
      rateCupPerUsd: rateCupPerUsd,
      recordedAt: DateTime.fromMillisecondsSinceEpoch(recordedAtMs),
    );
  }
}

/// DTO de entrada para registrar una compra de insumo.
class SupplyPurchaseDraftDto {
  const SupplyPurchaseDraftDto({
    required this.supplyId,
    required this.quantity,
    required this.unit,
    required this.totalPaidCup,
    required this.unitPriceCup,
  });

  factory SupplyPurchaseDraftDto.fromDomain(SupplyPurchaseDraft draft) {
    return SupplyPurchaseDraftDto(
      supplyId: draft.supplyId,
      quantity: draft.quantity,
      unit: draft.unit,
      totalPaidCup: draft.totalPaidCup,
      unitPriceCup: draft.unitPriceCup,
    );
  }

  final String supplyId;
  final double quantity;
  final String unit;
  final int totalPaidCup;
  final int unitPriceCup;
}

/// DTO de compra registrada con respaldo del estado anterior del insumo.
class RecordedSupplyPurchaseDto {
  const RecordedSupplyPurchaseDto({
    required this.purchaseId,
    required this.updatedSupply,
    required this.previousLastPriceCup,
    this.previousPrevPriceCup,
    this.previousPurchasedAtMs,
    this.previousStock = 0,
    this.newStock = 0,
  });

  factory RecordedSupplyPurchaseDto.fromDomain(RecordedSupplyPurchase record) {
    final s = record.updatedSupply;
    return RecordedSupplyPurchaseDto(
      purchaseId: record.purchaseId,
      updatedSupply: SupplyDto(
        id: s.id,
        name: s.name,
        buyUnit: s.buyUnit,
        lastPriceCup: s.lastPriceCup,
        previousPriceCup: s.previousPriceCup,
        lastPurchasedAtMs: s.lastPurchasedAt?.millisecondsSinceEpoch,
        stockQuantity: s.stockQuantity,
        minStock: s.minStock,
      ),
      previousLastPriceCup: record.previousLastPriceCup,
      previousPrevPriceCup: record.previousPrevPriceCup,
      previousPurchasedAtMs: record.previousPurchasedAt?.millisecondsSinceEpoch,
      previousStock: record.previousStock,
      newStock: record.newStock,
    );
  }

  final String purchaseId;
  final SupplyDto updatedSupply;
  final int previousLastPriceCup;
  final int? previousPrevPriceCup;
  final int? previousPurchasedAtMs;
  final double previousStock;
  final double newStock;

  RecordedSupplyPurchase toDomain() {
    return RecordedSupplyPurchase(
      purchaseId: purchaseId,
      updatedSupply: updatedSupply.toDomain(),
      previousLastPriceCup: previousLastPriceCup,
      previousPrevPriceCup: previousPrevPriceCup,
      previousPurchasedAt: previousPurchasedAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(previousPurchasedAtMs!)
          : null,
      previousStock: previousStock,
      newStock: newStock,
    );
  }
}

/// DTO de impacto de cambio de precio sobre la receta principal afectada.
class SupplyRecipeImpactDto {
  const SupplyRecipeImpactDto({
    required this.productId,
    required this.productName,
    required this.versionCode,
    required this.currentUnitCostCup,
    required this.projectedUnitCostCup,
  });

  final String productId;
  final String productName;
  final String versionCode;
  final int currentUnitCostCup;
  final int projectedUnitCostCup;

  SupplyRecipeImpact toDomain() {
    return SupplyRecipeImpact(
      productId: productId,
      productName: productName,
      versionCode: versionCode,
      currentUnitCostCup: currentUnitCostCup,
      projectedUnitCostCup: projectedUnitCostCup,
    );
  }
}

/// DTO de versión de receta con costo de hoy para S13 Calculadora de precio.
class VersionPricingOptionDto {
  const VersionPricingOptionDto({
    required this.versionId,
    required this.productId,
    required this.productName,
    required this.versionCode,
    required this.versionTitle,
    required this.expectedYield,
    required this.currentPriceCup,
    required this.todayUnitCostCup,
    required this.todayBatchCostCup,
  });

  final String versionId;
  final String productId;
  final String productName;
  final String versionCode;
  final String versionTitle;
  final int expectedYield;
  final int currentPriceCup;
  final int todayUnitCostCup;
  final int todayBatchCostCup;

  VersionPricingOption toDomain() {
    return VersionPricingOption(
      versionId: versionId,
      productId: productId,
      productName: productName,
      versionCode: versionCode,
      versionTitle: versionTitle,
      expectedYield: expectedYield,
      currentPriceCup: currentPriceCup,
      todayUnitCostCup: todayUnitCostCup,
      todayBatchCostCup: todayBatchCostCup,
    );
  }
}
