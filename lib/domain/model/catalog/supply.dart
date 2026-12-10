import 'package:recetas/domain/model/catalog/warehouse_models.dart';

/// Insumo registrado en la panadería (harina, aceite, azúcar, huevos, etc.).
class Supply {
  const Supply({
    required this.id,
    required this.name,
    required this.buyUnit,
    required this.lastPriceCup,
    this.previousPriceCup,
    this.lastPurchasedAt,
    this.stockQuantity = 0,
    this.minStock = 0,
  });

  final String id;
  final String name;
  final String buyUnit;
  final int lastPriceCup;
  final int? previousPriceCup;
  final DateTime? lastPurchasedAt;
  final double stockQuantity;
  final double minStock;

  /// Variación porcentual entre el precio anterior y el actual (`null` si no hay previo).
  int? get priceDeltaPct {
    final prev = previousPriceCup;
    if (prev == null || prev <= 0) return null;
    return (((lastPriceCup - prev) / prev) * 100).round();
  }

  /// Indica si el stock actual alcanzó o cayó por debajo del mínimo configurado.
  bool get isLowStock => minStock > 0 && stockQuantity <= minStock;

  /// Escala visual máxima para el frasco y barras de nivel en S50/S51.
  double get jarScaleMax {
    if (minStock > 0) {
      return stockQuantity > minStock * 2 ? stockQuantity * 1.15 : minStock * 2;
    }
    return stockQuantity > 0 ? stockQuantity * 1.25 : 1.0;
  }

  /// Proporción normalizada del stock actual dentro de [jarScaleMax] (`0..1`).
  double get stockRatio => (stockQuantity / jarScaleMax).clamp(0.0, 1.0);

  /// Proporción normalizada donde se ubica la marca del mínimo (`null` si no aplica).
  double? get minStockRatio =>
      minStock > 0 ? (minStock / jarScaleMax).clamp(0.0, 1.0) : null;
}

/// Borrador de compra de insumo para registrar en S53.
class SupplyPurchaseDraft {
  const SupplyPurchaseDraft({
    required this.supplyId,
    required this.quantity,
    required this.unit,
    required this.totalPaidCup,
  });

  final String supplyId;
  final double quantity;
  final String unit;
  final int totalPaidCup;

  int get unitPriceCup =>
      quantity > 0 ? (totalPaidCup / quantity).round() : totalPaidCup;
}

/// Resultado guardado de una compra con estado previo para poder deshacer.
class RecordedSupplyPurchase {
  const RecordedSupplyPurchase({
    required this.purchaseId,
    required this.updatedSupply,
    required this.previousLastPriceCup,
    this.previousPrevPriceCup,
    this.previousPurchasedAt,
    this.previousStock = 0,
    this.newStock = 0,
  });

  final String purchaseId;
  final Supply updatedSupply;
  final int previousLastPriceCup;
  final int? previousPrevPriceCup;
  final DateTime? previousPurchasedAt;
  final double previousStock;
  final double newStock;
}

/// Impacto estimado del nuevo precio de un insumo en la receta principal que lo usa.
class SupplyRecipeImpact {
  const SupplyRecipeImpact({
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

  int get deltaCup => projectedUnitCostCup - currentUnitCostCup;
}

/// Tasa de cambio USD ingresada por el usuario con su fecha.
class ExchangeRate {
  const ExchangeRate({
    required this.id,
    required this.rateCupPerUsd,
    required this.recordedAt,
  });

  final String id;
  final int rateCupPerUsd;
  final DateTime recordedAt;
}

/// Opción de versión de receta con su costo de hoy para la Calculadora (S13).
class VersionPricingOption {
  const VersionPricingOption({
    required this.versionId,
    required this.productId,
    required this.productName,
    required this.versionCode,
    required this.versionTitle,
    required this.expectedYield,
    required this.currentPriceCup,
    required this.todayUnitCostCup,
    this.todayBatchCostCup = 0,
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

  String get chipLabel => '$productName $versionCode';
}

/// Equivalencia entre unidad de compra de un insumo y unidad usada en receta.
class SupplyConversion {
  const SupplyConversion({
    required this.id,
    required this.recipeUnit,
    required this.unitsPerBuyUnit,
  });

  final String id;
  final String recipeUnit;
  final double unitsPerBuyUnit;
}

/// Registro histórico de una compra de insumo para S51.
class SupplyPurchaseRecord {
  const SupplyPurchaseRecord({
    required this.id,
    required this.quantity,
    required this.unit,
    required this.totalPaidCup,
    required this.unitPriceCup,
    required this.purchasedAt,
  });

  final String id;
  final double quantity;
  final String unit;
  final int totalPaidCup;
  final int unitPriceCup;
  final DateTime purchasedAt;
}

/// Uso de un insumo dentro de una versión de receta para S51.
class SupplyRecipeUsage {
  const SupplyRecipeUsage({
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
}

/// Detalle completo de un insumo para S51 (gráfica, recetas, equivalencias, historial y almacén).
class SupplyDetail {
  const SupplyDetail({
    required this.supply,
    required this.usdRate,
    required this.purchases,
    required this.usedInRecipes,
    required this.conversions,
    this.movements = const [],
    this.batchCapacities = const [],
  });

  final Supply supply;
  final int usdRate;
  final List<SupplyPurchaseRecord> purchases;
  final List<SupplyRecipeUsage> usedInRecipes;
  final List<SupplyConversion> conversions;
  final List<SupplyMovement> movements;
  final List<SupplyBatchCapacity> batchCapacities;
}

/// Línea borrador de equivalencia al crear o editar un insumo en S52.
class SupplyConversionDraft {
  const SupplyConversionDraft({
    required this.recipeUnit,
    required this.unitsPerBuyUnit,
  });

  final String recipeUnit;
  final double unitsPerBuyUnit;
}

/// Borrador para crear o actualizar un insumo con sus equivalencias en S52.
class SupplyDraft {
  const SupplyDraft({
    this.id,
    required this.name,
    required this.buyUnit,
    required this.priceCup,
    required this.conversions,
    this.minStock,
  });

  final String? id;
  final String name;
  final String buyUnit;
  final int priceCup;
  final List<SupplyConversionDraft> conversions;
  final double? minStock;
}
