import 'package:recetas/domain/model/catalog/models.dart';

/// DTO de movimiento en almacén con mapeo desde SQLite hacia dominio.
class SupplyMovementDto {
  const SupplyMovementDto({
    required this.id,
    required this.supplyId,
    required this.kindRaw,
    required this.deltaQty,
    required this.resultingStock,
    required this.costImpactCup,
    this.batchId,
    this.purchaseId,
    this.note,
    required this.createdAtMs,
  });

  factory SupplyMovementDto.fromMap(Map<String, Object?> map) {
    return SupplyMovementDto(
      id: map['id']! as String,
      supplyId: map['supply_id']! as String,
      kindRaw: map['kind']! as String,
      deltaQty: (map['delta_qty']! as num).toDouble(),
      resultingStock: (map['resulting_stock']! as num).toDouble(),
      costImpactCup: (map['cost_impact_cup'] as num?)?.toInt() ?? 0,
      batchId: map['batch_id'] as String?,
      purchaseId: map['purchase_id'] as String?,
      note: map['note'] as String?,
      createdAtMs: (map['created_at']! as num).toInt(),
    );
  }

  final String id;
  final String supplyId;
  final String kindRaw;
  final double deltaQty;
  final double resultingStock;
  final int costImpactCup;
  final String? batchId;
  final String? purchaseId;
  final String? note;
  final int createdAtMs;

  SupplyMovement toDomain() {
    return SupplyMovement(
      id: id,
      supplyId: supplyId,
      kind: SupplyMovementKind.fromRaw(kindRaw),
      deltaQty: deltaQty,
      resultingStock: resultingStock,
      costImpactCup: costImpactCup,
      batchId: batchId,
      purchaseId: purchaseId,
      note: note,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMs),
    );
  }
}

/// DTO de capacidad de tandas de un insumo según su stock disponible.
class SupplyBatchCapacityDto {
  const SupplyBatchCapacityDto({
    required this.productId,
    required this.productName,
    required this.versionId,
    required this.versionCode,
    required this.requiredPerBatchBuyUnit,
    required this.estimatedBatches,
  });

  final String productId;
  final String productName;
  final String versionId;
  final String versionCode;
  final double requiredPerBatchBuyUnit;
  final int estimatedBatches;

  SupplyBatchCapacity toDomain() {
    return SupplyBatchCapacity(
      productId: productId,
      productName: productName,
      versionId: versionId,
      versionCode: versionCode,
      requiredPerBatchBuyUnit: requiredPerBatchBuyUnit,
      estimatedBatches: estimatedBatches,
    );
  }
}

/// DTO de ítem de lista de compras para S54.
class ShoppingListItemDto {
  const ShoppingListItemDto({
    required this.supplyId,
    required this.supplyName,
    required this.buyUnit,
    required this.currentStock,
    required this.minStock,
    required this.suggestedBuyQty,
    required this.unitPriceCup,
    required this.estimatedCostCup,
    required this.isCritical,
  });

  final String supplyId;
  final String supplyName;
  final String buyUnit;
  final double currentStock;
  final double minStock;
  final double suggestedBuyQty;
  final int unitPriceCup;
  final int estimatedCostCup;
  final bool isCritical;

  ShoppingListItem toDomain() {
    return ShoppingListItem(
      supplyId: supplyId,
      supplyName: supplyName,
      buyUnit: buyUnit,
      currentStock: currentStock,
      minStock: minStock,
      suggestedBuyQty: suggestedBuyQty,
      unitPriceCup: unitPriceCup,
      estimatedCostCup: estimatedCostCup,
      isCritical: isCritical,
    );
  }
}

/// DTO de entrada para guardar un conteo físico de almacén en S55.
class StockCountDraftDto {
  const StockCountDraftDto({
    required this.supplyId,
    required this.actualQuantity,
    required this.reasonRaw,
    this.note,
  });

  factory StockCountDraftDto.fromDomain(StockCountDraft draft) {
    return StockCountDraftDto(
      supplyId: draft.supplyId,
      actualQuantity: draft.actualQuantity,
      reasonRaw: draft.reason.raw,
      note: draft.note,
    );
  }

  final String supplyId;
  final double actualQuantity;
  final String reasonRaw;
  final String? note;
}

/// DTO de resultado al registrar un conteo físico de almacén.
class StockCountResultDto {
  const StockCountResultDto({
    required this.supplyId,
    required this.previousStock,
    required this.newStock,
    required this.deltaQty,
    required this.kindRaw,
    required this.costImpactCup,
  });

  final String supplyId;
  final double previousStock;
  final double newStock;
  final double deltaQty;
  final String kindRaw;
  final int costImpactCup;

  StockCountResult toDomain() {
    return StockCountResult(
      supplyId: supplyId,
      previousStock: previousStock,
      newStock: newStock,
      deltaQty: deltaQty,
      kind: SupplyMovementKind.fromRaw(kindRaw),
      costImpactCup: costImpactCup,
    );
  }
}

/// DTO de vista previa de consumo de almacén antes de hornear (S22).
class BatchStockPreviewLineDto {
  const BatchStockPreviewLineDto({
    required this.supplyId,
    required this.supplyName,
    required this.buyUnit,
    required this.recipeQty,
    required this.recipeUnit,
    required this.deductBuyUnit,
    required this.currentStock,
    required this.afterStock,
    required this.shortageBuyUnit,
    required this.isLowAfter,
  });

  final String supplyId;
  final String supplyName;
  final String buyUnit;
  final double recipeQty;
  final String recipeUnit;
  final double deductBuyUnit;
  final double currentStock;
  final double afterStock;
  final double shortageBuyUnit;
  final bool isLowAfter;

  BatchStockPreviewLine toDomain() {
    return BatchStockPreviewLine(
      supplyId: supplyId,
      supplyName: supplyName,
      buyUnit: buyUnit,
      recipeQty: recipeQty,
      recipeUnit: recipeUnit,
      deductBuyUnit: deductBuyUnit,
      currentStock: currentStock,
      afterStock: afterStock,
      shortageBuyUnit: shortageBuyUnit,
      isLowAfter: isLowAfter,
    );
  }
}
