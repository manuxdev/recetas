/// Tipo de movimiento registrado sobre el inventario de un insumo.
enum SupplyMovementKind {
  purchase('purchase'),
  batchUse('batch_use'),
  batchAdjust('batch_adjust'),
  countOk('count_ok'),
  countLoss('count_loss'),
  countAdjust('count_adjust');

  const SupplyMovementKind(this.raw);

  final String raw;

  static SupplyMovementKind fromRaw(String raw) {
    return switch (raw) {
      'purchase' => SupplyMovementKind.purchase,
      'batch_use' => SupplyMovementKind.batchUse,
      'batch_adjust' => SupplyMovementKind.batchAdjust,
      'count_ok' => SupplyMovementKind.countOk,
      'count_loss' => SupplyMovementKind.countLoss,
      'count_adjust' => SupplyMovementKind.countAdjust,
      _ => SupplyMovementKind.countAdjust,
    };
  }
}

/// Registro histórico de entrada, descuento o conteo en almacén (S51).
class SupplyMovement {
  const SupplyMovement({
    required this.id,
    required this.supplyId,
    required this.kind,
    required this.deltaQty,
    required this.resultingStock,
    this.costImpactCup = 0,
    this.batchId,
    this.purchaseId,
    this.note,
    required this.createdAt,
  });

  final String id;
  final String supplyId;
  final SupplyMovementKind kind;
  final double deltaQty;
  final double resultingStock;
  final int costImpactCup;
  final String? batchId;
  final String? purchaseId;
  final String? note;
  final DateTime createdAt;
}

/// Capacidad estimada en tandas según el stock disponible de un insumo (S51).
class SupplyBatchCapacity {
  const SupplyBatchCapacity({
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
}

/// Renglón sugerido en la lista de compras "Para comprar" (S54).
class ShoppingListItem {
  const ShoppingListItem({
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
}

/// Motivo seleccionado al ajustar un conteo físico de almacén (S55).
enum StockCountReason {
  countingError('counting_error'),
  spoiledOrSpilled('spoiled_or_spilled'),
  usedAtHome('used_at_home');

  const StockCountReason(this.raw);

  final String raw;

  static StockCountReason fromRaw(String raw) {
    return switch (raw) {
      'spoiled_or_spilled' => StockCountReason.spoiledOrSpilled,
      'used_at_home' => StockCountReason.usedAtHome,
      _ => StockCountReason.countingError,
    };
  }
}

/// Borrador de entrada para guardar un conteo físico en S55.
class StockCountDraft {
  const StockCountDraft({
    required this.supplyId,
    required this.actualQuantity,
    required this.reason,
    this.note,
  });

  final String supplyId;
  final double actualQuantity;
  final StockCountReason reason;
  final String? note;
}

/// Resultado guardado tras registrar un conteo físico en S55.
class StockCountResult {
  const StockCountResult({
    required this.supplyId,
    required this.previousStock,
    required this.newStock,
    required this.deltaQty,
    required this.kind,
    required this.costImpactCup,
  });

  final String supplyId;
  final double previousStock;
  final double newStock;
  final double deltaQty;
  final SupplyMovementKind kind;
  final int costImpactCup;
}

/// Vista previa de descuento de almacén antes de hornear una tanda (S22).
class BatchStockPreviewLine {
  const BatchStockPreviewLine({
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

  bool get hasShortage => shortageBuyUnit > 0.0001;
}
