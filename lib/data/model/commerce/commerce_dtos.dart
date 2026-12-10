import 'package:recetas/domain/model/commerce/models.dart';

class SaleBatchOptionDto {
  const SaleBatchOptionDto({
    required this.batchId,
    required this.batchNumber,
    required this.versionCode,
    required this.completedAtMs,
    required this.availableAtHome,
    required this.unitCostCup,
    required this.totalCostCup,
    required this.goodUnits,
  });

  final String batchId;
  final int batchNumber;
  final String versionCode;
  final int completedAtMs;
  final int availableAtHome;
  final int unitCostCup;
  final int totalCostCup;
  final int goodUnits;

  SaleBatchOption toDomain() {
    return SaleBatchOption(
      batchId: batchId,
      batchNumber: batchNumber,
      versionCode: versionCode,
      completedAt: DateTime.fromMillisecondsSinceEpoch(completedAtMs),
      availableAtHome: availableAtHome,
      unitCostCup: unitCostCup,
      totalCostCup: totalCostCup,
      goodUnits: goodUnits,
    );
  }
}

class QuickSaleDraftDto {
  const QuickSaleDraftDto({
    required this.productId,
    required this.totalUnits,
    required this.totalAmountCup,
    required this.paymentMethodRaw,
    this.preferredFirstBatchId,
  });

  factory QuickSaleDraftDto.fromDomain(QuickSaleDraft draft) {
    return QuickSaleDraftDto(
      productId: draft.productId,
      totalUnits: draft.totalUnits,
      totalAmountCup: draft.totalAmountCup,
      paymentMethodRaw: draft.paymentMethod == PaymentMethod.transfer
          ? 'transfer'
          : 'cash',
      preferredFirstBatchId: draft.preferredFirstBatchId,
    );
  }

  final String productId;
  final int totalUnits;
  final int totalAmountCup;
  final String paymentMethodRaw;
  final String? preferredFirstBatchId;
}

class RecordedSaleDto {
  const RecordedSaleDto({
    required this.saleIds,
    required this.productId,
    required this.productName,
    required this.unitsSold,
    required this.totalAmountCup,
    required this.profitCup,
  });

  final List<String> saleIds;
  final String productId;
  final String productName;
  final int unitsSold;
  final int totalAmountCup;
  final int profitCup;

  RecordedSale toDomain() {
    return RecordedSale(
      saleIds: saleIds,
      productId: productId,
      productName: productName,
      unitsSold: unitsSold,
      totalAmountCup: totalAmountCup,
      profitCup: profitCup,
    );
  }
}

class SellingPointDto {
  const SellingPointDto({
    required this.id,
    required this.name,
    required this.iconKey,
    this.phone,
    required this.paysOnDelivery,
  });

  factory SellingPointDto.fromMap(Map<String, Object?> map) {
    return SellingPointDto(
      id: map['id']! as String,
      name: map['name']! as String,
      iconKey: (map['icon_key'] as String?) ?? 'storefront',
      phone: map['phone'] as String?,
      paysOnDelivery: ((map['pays_on_delivery'] as num?)?.toInt() ?? 0) == 1,
    );
  }

  final String id;
  final String name;
  final String iconKey;
  final String? phone;
  final bool paysOnDelivery;

  SellingPoint toDomain() {
    return SellingPoint(
      id: id,
      name: name,
      iconKey: iconKey,
      phone: phone,
      paysOnDelivery: paysOnDelivery,
    );
  }
}

class SellingPointSummaryDto {
  const SellingPointSummaryDto({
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

  final SellingPointDto point;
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

  SellingPointSummary toDomain() {
    return SellingPointSummary(
      point: point.toDomain(),
      unitsThere: unitsThere,
      amountOwedCup: amountOwedCup,
      hasOldUnits: hasOldUnits,
      daysSinceLastDelivery: daysSinceLastDelivery,
      demandPercent: demandPercent,
      suggestedProductId: suggestedProductId,
      suggestedProductName: suggestedProductName,
      suggestedUnits: suggestedUnits,
      lastSoldUnits: lastSoldUnits,
      lastDeliveredUnits: lastDeliveredUnits,
      lastClosedDaysAgo: lastClosedDaysAgo,
    );
  }
}

class PlaceProductOptionDto {
  const PlaceProductOptionDto({
    required this.productId,
    required this.productName,
    required this.availableAtHome,
    required this.placeUnitPriceCup,
  });

  final String productId;
  final String productName;
  final int availableAtHome;
  final int placeUnitPriceCup;

  PlaceProductOption toDomain() {
    return PlaceProductOption(
      productId: productId,
      productName: productName,
      availableAtHome: availableAtHome,
      placeUnitPriceCup: placeUnitPriceCup,
    );
  }
}

class DeliveryLineDraftDto {
  const DeliveryLineDraftDto({
    required this.productId,
    required this.units,
    required this.unitPriceCup,
  });

  factory DeliveryLineDraftDto.fromDomain(DeliveryLineDraft draft) {
    return DeliveryLineDraftDto(
      productId: draft.productId,
      units: draft.units,
      unitPriceCup: draft.unitPriceCup,
    );
  }

  final String productId;
  final int units;
  final int unitPriceCup;
}

class RecordedDeliveryResultDto {
  const RecordedDeliveryResultDto({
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

  RecordedDeliveryResult toDomain() {
    return RecordedDeliveryResult(
      deliveryIds: deliveryIds,
      sellingPointId: sellingPointId,
      sellingPointName: sellingPointName,
      unitsDelivered: unitsDelivered,
      previousUnitsOnStreet: previousUnitsOnStreet,
      newUnitsOnStreet: newUnitsOnStreet,
    );
  }
}

class OpenPlaceProductGroupDto {
  const OpenPlaceProductGroupDto({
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

  OpenPlaceProductGroup toDomain() {
    return OpenPlaceProductGroup(
      productId: productId,
      productName: productName,
      unitsThere: unitsThere,
      unitPriceCup: unitPriceCup,
      oldestDeliveryAgeDays: oldestDeliveryAgeDays,
    );
  }
}

class SettlementContextDto {
  const SettlementContextDto({
    required this.point,
    required this.products,
    required this.priorOwedCup,
    this.daysSinceLastDelivery,
  });

  final SellingPointDto point;
  final List<OpenPlaceProductGroupDto> products;
  final int priorOwedCup;
  final int? daysSinceLastDelivery;

  SettlementContext toDomain() {
    return SettlementContext(
      point: point.toDomain(),
      products: products.map((e) => e.toDomain()).toList(),
      priorOwedCup: priorOwedCup,
      daysSinceLastDelivery: daysSinceLastDelivery,
    );
  }
}

class ProductSettlementInputDto {
  const ProductSettlementInputDto({
    required this.productId,
    required this.unitsSold,
    required this.unitsLost,
  });

  factory ProductSettlementInputDto.fromDomain(ProductSettlementInput input) {
    return ProductSettlementInputDto(
      productId: input.productId,
      unitsSold: input.unitsSold,
      unitsLost: input.unitsLost,
    );
  }

  final String productId;
  final int unitsSold;
  final int unitsLost;
}

class CloseSettlementDraftDto {
  const CloseSettlementDraftDto({
    required this.sellingPointId,
    required this.lines,
    required this.receivedAmountCup,
  });

  factory CloseSettlementDraftDto.fromDomain(CloseSettlementDraft draft) {
    return CloseSettlementDraftDto(
      sellingPointId: draft.sellingPointId,
      lines: draft.lines.map(ProductSettlementInputDto.fromDomain).toList(),
      receivedAmountCup: draft.receivedAmountCup,
    );
  }

  final String sellingPointId;
  final List<ProductSettlementInputDto> lines;
  final int receivedAmountCup;
}

class ClosedSettlementResultDto {
  const ClosedSettlementResultDto({
    required this.settlementIds,
    required this.unitsRemainingThere,
    required this.remainingOwedCup,
  });

  final List<String> settlementIds;
  final int unitsRemainingThere;
  final int remainingOwedCup;

  ClosedSettlementResult toDomain() {
    return ClosedSettlementResult(
      settlementIds: settlementIds,
      unitsRemainingThere: unitsRemainingThere,
      remainingOwedCup: remainingOwedCup,
    );
  }
}

class SalesActivityItemDto {
  const SalesActivityItemDto({
    required this.id,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.amountCup,
    required this.timestampMs,
    this.paymentMethod,
  });

  final String id;
  final SalesActivityKind kind;
  final String title;
  final String subtitle;
  final int amountCup;
  final int timestampMs;
  final PaymentMethod? paymentMethod;

  SalesActivityItem toDomain() {
    return SalesActivityItem(
      id: id,
      kind: kind,
      title: title,
      subtitle: subtitle,
      amountCup: amountCup,
      timestamp: DateTime.fromMillisecondsSinceEpoch(timestampMs),
      paymentMethod: paymentMethod,
    );
  }
}

class SalesOverviewDto {
  const SalesOverviewDto({
    required this.period,
    required this.hasAnySalesOrDeliveries,
    required this.totalHomeUnitsAvailable,
    this.primaryHomeProductName,
    required this.primaryHomeProductUnits,
    required this.moneyInCup,
    required this.unitsSold,
    required this.profitCup,
    required this.placesCount,
    required this.unitsOnStreet,
    required this.amountOwedCup,
    required this.placesAlertCount,
    required this.sellingPoints,
    required this.items,
  });

  final SalesFeedPeriod period;
  final bool hasAnySalesOrDeliveries;
  final int totalHomeUnitsAvailable;
  final String? primaryHomeProductName;
  final int primaryHomeProductUnits;
  final int moneyInCup;
  final int unitsSold;
  final int profitCup;
  final int placesCount;
  final int unitsOnStreet;
  final int amountOwedCup;
  final int placesAlertCount;
  final List<SellingPointSummaryDto> sellingPoints;
  final List<SalesActivityItemDto> items;

  SalesOverview toDomain() {
    return SalesOverview(
      period: period,
      hasAnySalesOrDeliveries: hasAnySalesOrDeliveries,
      totalHomeUnitsAvailable: totalHomeUnitsAvailable,
      primaryHomeProductName: primaryHomeProductName,
      primaryHomeProductUnits: primaryHomeProductUnits,
      moneyInCup: moneyInCup,
      unitsSold: unitsSold,
      profitCup: profitCup,
      placesCount: placesCount,
      unitsOnStreet: unitsOnStreet,
      amountOwedCup: amountOwedCup,
      placesAlertCount: placesAlertCount,
      sellingPoints: sellingPoints.map((e) => e.toDomain()).toList(),
      items: items.map((e) => e.toDomain()).toList(),
    );
  }
}
