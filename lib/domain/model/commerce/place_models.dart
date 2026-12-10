/// Punto de venta donde el panadero deja unidades y cuadra después.
class SellingPoint {
  const SellingPoint({
    required this.id,
    required this.name,
    required this.iconKey,
    this.phone,
    this.paysOnDelivery = false,
  });

  final String id;
  final String name;
  final String iconKey;
  final String? phone;
  final bool paysOnDelivery;
}

/// Resumen operativo de un lugar de venta para S63, S64 y S30/S60.
class SellingPointSummary {
  const SellingPointSummary({
    required this.point,
    required this.unitsThere,
    required this.amountOwedCup,
    required this.hasOldUnits,
    this.daysSinceLastDelivery,
    required this.demandPercent,
    this.suggestedProductId,
    this.suggestedProductName,
    this.suggestedUnits,
    this.lastSoldUnits,
    this.lastDeliveredUnits,
    this.lastClosedDaysAgo,
  });

  final SellingPoint point;
  final int unitsThere;
  final int amountOwedCup;
  final bool hasOldUnits;
  final int? daysSinceLastDelivery;
  final int demandPercent;
  final String? suggestedProductId;
  final String? suggestedProductName;
  final int? suggestedUnits;
  final int? lastSoldUnits;
  final int? lastDeliveredUnits;
  final int? lastClosedDaysAgo;
}

/// Producto disponible en casa con el precio vigente para un lugar en S63.
class PlaceProductOption {
  const PlaceProductOption({
    required this.productId,
    required this.productName,
    required this.availableAtHome,
    required this.placeUnitPriceCup,
  });

  final String productId;
  final String productName;
  final int availableAtHome;
  final int placeUnitPriceCup;
}

/// Línea de entrega hacia un lugar para registrar desde S63.
class DeliveryLineDraft {
  const DeliveryLineDraft({
    required this.productId,
    required this.units,
    required this.unitPriceCup,
  });

  final String productId;
  final int units;
  final int unitPriceCup;
}

/// Resultado de confirmar una entrega en S63 con el salto de "En la calle".
class RecordedDeliveryResult {
  const RecordedDeliveryResult({
    required this.deliveryIds,
    required this.sellingPointId,
    required this.sellingPointName,
    required this.unitsDelivered,
    required this.previousUnitsOnStreet,
    required this.newUnitsOnStreet,
  });

  final List<String> deliveryIds;
  final String sellingPointId;
  final String sellingPointName;
  final int unitsDelivered;
  final int previousUnitsOnStreet;
  final int newUnitsOnStreet;
}

/// Producto abierto pendiente de cuadrar dentro de un lugar (S64).
class OpenPlaceProductGroup {
  const OpenPlaceProductGroup({
    required this.productId,
    required this.productName,
    required this.unitsThere,
    required this.unitPriceCup,
    required this.oldestDeliveryAgeDays,
  });

  final String productId;
  final String productName;
  final int unitsThere;
  final int unitPriceCup;
  final int oldestDeliveryAgeDays;
}

/// Contexto completo para la pantalla Cuadre (S64) de un lugar.
class SettlementContext {
  const SettlementContext({
    required this.point,
    required this.products,
    required this.priorOwedCup,
    this.daysSinceLastDelivery,
  });

  final SellingPoint point;
  final List<OpenPlaceProductGroup> products;
  final int priorOwedCup;
  final int? daysSinceLastDelivery;
}

/// Conteo de unidades de un producto al cerrar un cuadre (S64).
class ProductSettlementInput {
  const ProductSettlementInput({
    required this.productId,
    required this.unitsSold,
    required this.unitsLost,
  });

  final String productId;
  final int unitsSold;
  final int unitsLost;
}

/// Borrador completo de cierre de cuadre en un lugar (S64).
class CloseSettlementDraft {
  const CloseSettlementDraft({
    required this.sellingPointId,
    required this.lines,
    required this.receivedAmountCup,
  });

  final String sellingPointId;
  final List<ProductSettlementInput> lines;
  final int receivedAmountCup;
}

/// Resultado tras cerrar un cuadre en SQLite.
class ClosedSettlementResult {
  const ClosedSettlementResult({
    required this.settlementIds,
    required this.unitsRemainingThere,
    required this.remainingOwedCup,
  });

  final List<String> settlementIds;
  final int unitsRemainingThere;
  final int remainingOwedCup;
}

/// Precio de un producto en casa vs en un lugar específico (S61).
class PlaceProductPrice {
  const PlaceProductPrice({
    required this.productId,
    required this.productName,
    required this.homePriceCup,
    required this.placePriceCup,
  });

  final String productId;
  final String productName;
  final int homePriceCup;
  final int placePriceCup;

  int get diffFromHomeCup => placePriceCup - homePriceCup;
}

/// Datos iniciales para crear o editar un lugar en S61.
class SellingPointEditData {
  const SellingPointEditData({this.point, required this.productPrices});

  final SellingPoint? point;
  final List<PlaceProductPrice> productPrices;
}

/// Borrador para crear o actualizar un lugar y sus precios por producto (S61).
class SellingPointDraft {
  const SellingPointDraft({
    this.id,
    required this.name,
    required this.iconKey,
    this.phone,
    required this.paysOnDelivery,
    required this.productPrices,
  });

  final String? id;
  final String name;
  final String iconKey;
  final String? phone;
  final bool paysOnDelivery;
  final Map<String, int> productPrices;
}

/// Estado actual y frescura de las unidades de un producto en un lugar (S62/S65).
class PlaceUnitStatus {
  const PlaceUnitStatus({
    required this.productId,
    required this.productName,
    required this.unitsThere,
    required this.oldestAgeDays,
    required this.shelfLifeDays,
    required this.unitPriceCup,
    required this.unitCostCup,
  });

  final String productId;
  final String productName;
  final int unitsThere;
  final int oldestAgeDays;
  final int shelfLifeDays;
  final int unitPriceCup;
  final int unitCostCup;

  double get freshnessRatio =>
      shelfLifeDays > 0 ? (oldestAgeDays / shelfLifeDays).clamp(0.0, 1.0) : 0.0;

  bool get isAging =>
      freshnessRatio >= 0.8 || oldestAgeDays >= shelfLifeDays - 1;
}

/// Registro histórico de un cuadre o devolución en un lugar (S62).
class PlaceSettlementHistoryEntry {
  const PlaceSettlementHistoryEntry({
    required this.settledAt,
    required this.unitsSold,
    required this.unitsLost,
    required this.unitsReturned,
    required this.expectedAmountCup,
    required this.receivedAmountCup,
  });

  final DateTime settledAt;
  final int unitsSold;
  final int unitsLost;
  final int unitsReturned;
  final int expectedAmountCup;
  final int receivedAmountCup;
}

/// Detalle operativo completo de un lugar de venta para S62.
class PlaceDetail {
  const PlaceDetail({
    required this.summary,
    required this.monthProfitCup,
    required this.monthRevenueCup,
    required this.currentUnits,
    required this.settlementHistory,
  });

  final SellingPointSummary summary;
  final int monthProfitCup;
  final int monthRevenueCup;
  final List<PlaceUnitStatus> currentUnits;
  final List<PlaceSettlementHistoryEntry> settlementHistory;
}

/// Línea de devolución o pérdida de un producto al recoger de un lugar (S65).
class PlaceReturnLineDraft {
  const PlaceReturnLineDraft({
    required this.productId,
    required this.unitsReturned,
    required this.unitsLost,
  });

  final String productId;
  final int unitsReturned;
  final int unitsLost;
}

/// Borrador completo para registrar devoluciones y pérdidas en S65.
class PlaceReturnDraft {
  const PlaceReturnDraft({required this.sellingPointId, required this.lines});

  final String sellingPointId;
  final List<PlaceReturnLineDraft> lines;
}

/// Resultado de confirmar S65 con unidades devueltas y costo perdido.
class RecordedPlaceReturn {
  const RecordedPlaceReturn({
    required this.totalReturnedUnits,
    required this.totalLostUnits,
    required this.lossCostCup,
  });

  final int totalReturnedUnits;
  final int totalLostUnits;
  final int lossCostCup;
}
