import 'package:recetas/data/model/commerce/commerce_dtos.dart';
import 'package:recetas/domain/model/commerce/models.dart';

/// DTO de precio comparativo de un producto en casa vs en un lugar (S61).
class PlaceProductPriceDto {
  const PlaceProductPriceDto({
    required this.productId,
    required this.productName,
    required this.homePriceCup,
    required this.placePriceCup,
  });

  final String productId;
  final String productName;
  final int homePriceCup;
  final int placePriceCup;

  PlaceProductPrice toDomain() {
    return PlaceProductPrice(
      productId: productId,
      productName: productName,
      homePriceCup: homePriceCup,
      placePriceCup: placePriceCup,
    );
  }
}

/// DTO de datos iniciales para editar o crear un lugar (S61).
class SellingPointEditDataDto {
  const SellingPointEditDataDto({this.point, required this.productPrices});

  final SellingPointDto? point;
  final List<PlaceProductPriceDto> productPrices;

  SellingPointEditData toDomain() {
    return SellingPointEditData(
      point: point?.toDomain(),
      productPrices: productPrices.map((e) => e.toDomain()).toList(),
    );
  }
}

/// DTO de borrador para guardar un lugar y sus precios por producto (S61).
class SellingPointDraftDto {
  const SellingPointDraftDto({
    this.id,
    required this.name,
    required this.iconKey,
    this.phone,
    required this.paysOnDelivery,
    required this.productPrices,
  });

  factory SellingPointDraftDto.fromDomain(SellingPointDraft draft) {
    return SellingPointDraftDto(
      id: draft.id,
      name: draft.name,
      iconKey: draft.iconKey,
      phone: draft.phone,
      paysOnDelivery: draft.paysOnDelivery,
      productPrices: Map<String, int>.from(draft.productPrices),
    );
  }

  final String? id;
  final String name;
  final String iconKey;
  final String? phone;
  final bool paysOnDelivery;
  final Map<String, int> productPrices;
}

/// DTO de unidades activas y frescura por producto dentro de un lugar (S62/S65).
class PlaceUnitStatusDto {
  const PlaceUnitStatusDto({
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

  PlaceUnitStatus toDomain() {
    return PlaceUnitStatus(
      productId: productId,
      productName: productName,
      unitsThere: unitsThere,
      oldestAgeDays: oldestAgeDays,
      shelfLifeDays: shelfLifeDays,
      unitPriceCup: unitPriceCup,
      unitCostCup: unitCostCup,
    );
  }
}

/// DTO de historial de cuadre o movimiento en un lugar (S62).
class PlaceSettlementHistoryEntryDto {
  const PlaceSettlementHistoryEntryDto({
    required this.settledAtMs,
    required this.unitsSold,
    required this.unitsLost,
    required this.unitsReturned,
    required this.expectedAmountCup,
    required this.receivedAmountCup,
  });

  final int settledAtMs;
  final int unitsSold;
  final int unitsLost;
  final int unitsReturned;
  final int expectedAmountCup;
  final int receivedAmountCup;

  PlaceSettlementHistoryEntry toDomain() {
    return PlaceSettlementHistoryEntry(
      settledAt: DateTime.fromMillisecondsSinceEpoch(settledAtMs),
      unitsSold: unitsSold,
      unitsLost: unitsLost,
      unitsReturned: unitsReturned,
      expectedAmountCup: expectedAmountCup,
      receivedAmountCup: receivedAmountCup,
    );
  }
}

/// DTO del detalle operativo completo de un lugar de venta (S62).
class PlaceDetailDto {
  const PlaceDetailDto({
    required this.summary,
    required this.monthProfitCup,
    required this.monthRevenueCup,
    required this.currentUnits,
    required this.settlementHistory,
  });

  final SellingPointSummaryDto summary;
  final int monthProfitCup;
  final int monthRevenueCup;
  final List<PlaceUnitStatusDto> currentUnits;
  final List<PlaceSettlementHistoryEntryDto> settlementHistory;

  PlaceDetail toDomain() {
    return PlaceDetail(
      summary: summary.toDomain(),
      monthProfitCup: monthProfitCup,
      monthRevenueCup: monthRevenueCup,
      currentUnits: currentUnits.map((e) => e.toDomain()).toList(),
      settlementHistory: settlementHistory.map((e) => e.toDomain()).toList(),
    );
  }
}

/// DTO de línea de devolución o pérdida para S65.
class PlaceReturnLineDraftDto {
  const PlaceReturnLineDraftDto({
    required this.productId,
    required this.unitsReturned,
    required this.unitsLost,
  });

  factory PlaceReturnLineDraftDto.fromDomain(PlaceReturnLineDraft draft) {
    return PlaceReturnLineDraftDto(
      productId: draft.productId,
      unitsReturned: draft.unitsReturned,
      unitsLost: draft.unitsLost,
    );
  }

  final String productId;
  final int unitsReturned;
  final int unitsLost;
}

/// DTO de borrador completo para registrar devoluciones y pérdidas en S65.
class PlaceReturnDraftDto {
  const PlaceReturnDraftDto({
    required this.sellingPointId,
    required this.lines,
  });

  factory PlaceReturnDraftDto.fromDomain(PlaceReturnDraft draft) {
    return PlaceReturnDraftDto(
      sellingPointId: draft.sellingPointId,
      lines: draft.lines.map(PlaceReturnLineDraftDto.fromDomain).toList(),
    );
  }

  final String sellingPointId;
  final List<PlaceReturnLineDraftDto> lines;
}

/// DTO de resultado al confirmar devoluciones y pérdidas en S65.
class RecordedPlaceReturnDto {
  const RecordedPlaceReturnDto({
    required this.totalReturnedUnits,
    required this.totalLostUnits,
    required this.lossCostCup,
  });

  final int totalReturnedUnits;
  final int totalLostUnits;
  final int lossCostCup;

  RecordedPlaceReturn toDomain() {
    return RecordedPlaceReturn(
      totalReturnedUnits: totalReturnedUnits,
      totalLostUnits: totalLostUnits,
      lossCostCup: lossCostCup,
    );
  }
}
