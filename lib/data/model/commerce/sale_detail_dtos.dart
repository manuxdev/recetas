import 'package:recetas/data/model/commerce/commerce_dtos.dart';
import 'package:recetas/domain/model/commerce/models.dart';

/// Convierte [LossReason] a su clave persistida en SQLite.
String lossReasonToRaw(LossReason reason) {
  return switch (reason) {
    LossReason.broken => 'broken',
    LossReason.burned => 'burned',
    LossReason.stale => 'stale',
    LossReason.gifted => 'gifted',
    LossReason.eaten => 'eaten',
  };
}

class MixedSaleLineDraftDto {
  const MixedSaleLineDraftDto({
    required this.productId,
    required this.units,
    required this.amountCup,
  });

  factory MixedSaleLineDraftDto.fromDomain(MixedSaleLineDraft draft) {
    return MixedSaleLineDraftDto(
      productId: draft.productId,
      units: draft.units,
      amountCup: draft.amountCup,
    );
  }

  final String productId;
  final int units;
  final int amountCup;
}

class MixedSaleDraftDto {
  const MixedSaleDraftDto({
    required this.lines,
    required this.paymentMethodRaw,
  });

  factory MixedSaleDraftDto.fromDomain(MixedSaleDraft draft) {
    return MixedSaleDraftDto(
      lines: draft.lines.map(MixedSaleLineDraftDto.fromDomain).toList(),
      paymentMethodRaw: draft.paymentMethod == PaymentMethod.transfer
          ? 'transfer'
          : 'cash',
    );
  }

  final List<MixedSaleLineDraftDto> lines;
  final String paymentMethodRaw;
}

class RecordedMixedSaleDto {
  const RecordedMixedSaleDto({
    required this.saleGroupId,
    required this.saleIds,
    required this.totalUnits,
    required this.totalAmountCup,
    required this.profitCup,
    required this.productCount,
  });

  final String saleGroupId;
  final List<String> saleIds;
  final int totalUnits;
  final int totalAmountCup;
  final int profitCup;
  final int productCount;

  RecordedMixedSale toDomain() {
    return RecordedMixedSale(
      saleGroupId: saleGroupId,
      saleIds: saleIds,
      totalUnits: totalUnits,
      totalAmountCup: totalAmountCup,
      profitCup: profitCup,
      productCount: productCount,
    );
  }
}

class SaleBatchSliceDto {
  const SaleBatchSliceDto({
    required this.saleId,
    required this.batchId,
    required this.batchNumber,
    required this.versionCode,
    required this.units,
    required this.amountCup,
    required this.unitCostCup,
    required this.batchStartedAtMs,
  });

  final String saleId;
  final String batchId;
  final int batchNumber;
  final String versionCode;
  final int units;
  final int amountCup;
  final int unitCostCup;
  final int batchStartedAtMs;

  SaleBatchSlice toDomain() {
    return SaleBatchSlice(
      saleId: saleId,
      batchId: batchId,
      batchNumber: batchNumber,
      versionCode: versionCode,
      units: units,
      amountCup: amountCup,
      unitCostCup: unitCostCup,
      batchStartedAt: DateTime.fromMillisecondsSinceEpoch(batchStartedAtMs),
    );
  }
}

class SaleProductLineDetailDto {
  const SaleProductLineDetailDto({
    required this.productId,
    required this.productName,
    required this.units,
    required this.totalAmountCup,
    required this.totalCostCup,
    required this.slices,
  });

  final String productId;
  final String productName;
  final int units;
  final int totalAmountCup;
  final int totalCostCup;
  final List<SaleBatchSliceDto> slices;

  SaleProductLineDetail toDomain() {
    return SaleProductLineDetail(
      productId: productId,
      productName: productName,
      units: units,
      totalAmountCup: totalAmountCup,
      totalCostCup: totalCostCup,
      slices: slices.map((e) => e.toDomain()).toList(),
    );
  }
}

class SaleRowBackupDto {
  const SaleRowBackupDto({
    required this.id,
    this.saleGroupId,
    required this.batchId,
    required this.productId,
    required this.unitsSold,
    required this.totalAmountCup,
    required this.paymentMethodRaw,
    required this.soldAtMs,
  });

  factory SaleRowBackupDto.fromMap(Map<String, Object?> map) {
    return SaleRowBackupDto(
      id: map['id']! as String,
      saleGroupId: map['sale_group_id'] as String?,
      batchId: map['batch_id']! as String,
      productId: map['product_id']! as String,
      unitsSold: (map['units_sold']! as num).toInt(),
      totalAmountCup: (map['total_amount_cup']! as num).toInt(),
      paymentMethodRaw: map['payment_method']! as String,
      soldAtMs: (map['sold_at']! as num).toInt(),
    );
  }

  factory SaleRowBackupDto.fromDomain(SaleRowBackup backup) {
    return SaleRowBackupDto(
      id: backup.id,
      saleGroupId: backup.saleGroupId,
      batchId: backup.batchId,
      productId: backup.productId,
      unitsSold: backup.unitsSold,
      totalAmountCup: backup.totalAmountCup,
      paymentMethodRaw: backup.paymentMethod == PaymentMethod.transfer
          ? 'transfer'
          : 'cash',
      soldAtMs: backup.soldAt.millisecondsSinceEpoch,
    );
  }

  final String id;
  final String? saleGroupId;
  final String batchId;
  final String productId;
  final int unitsSold;
  final int totalAmountCup;
  final String paymentMethodRaw;
  final int soldAtMs;

  SaleRowBackup toDomain() {
    return SaleRowBackup(
      id: id,
      saleGroupId: saleGroupId,
      batchId: batchId,
      productId: productId,
      unitsSold: unitsSold,
      totalAmountCup: totalAmountCup,
      paymentMethod: paymentMethodRaw == 'transfer'
          ? PaymentMethod.transfer
          : PaymentMethod.cash,
      soldAt: DateTime.fromMillisecondsSinceEpoch(soldAtMs),
    );
  }
}

class SaleDetailDto {
  const SaleDetailDto({
    required this.saleGroupId,
    required this.isMixed,
    required this.soldAtMs,
    required this.paymentMethodRaw,
    required this.totalUnits,
    required this.totalAmountCup,
    required this.totalCostCup,
    required this.lines,
    required this.allSaleIds,
  });

  final String saleGroupId;
  final bool isMixed;
  final int soldAtMs;
  final String paymentMethodRaw;
  final int totalUnits;
  final int totalAmountCup;
  final int totalCostCup;
  final List<SaleProductLineDetailDto> lines;
  final List<String> allSaleIds;

  SaleDetail toDomain() {
    return SaleDetail(
      saleGroupId: saleGroupId,
      isMixed: isMixed,
      soldAt: DateTime.fromMillisecondsSinceEpoch(soldAtMs),
      paymentMethod: paymentMethodRaw == 'transfer'
          ? PaymentMethod.transfer
          : PaymentMethod.cash,
      totalUnits: totalUnits,
      totalAmountCup: totalAmountCup,
      totalCostCup: totalCostCup,
      lines: lines.map((e) => e.toDomain()).toList(),
      allSaleIds: allSaleIds,
    );
  }
}

class UpdateSaleDraftDto {
  const UpdateSaleDraftDto({
    required this.saleGroupId,
    required this.productId,
    required this.newUnits,
    required this.newTotalAmountCup,
    required this.paymentMethodRaw,
  });

  factory UpdateSaleDraftDto.fromDomain(UpdateSaleDraft draft) {
    return UpdateSaleDraftDto(
      saleGroupId: draft.saleGroupId,
      productId: draft.productId,
      newUnits: draft.newUnits,
      newTotalAmountCup: draft.newTotalAmountCup,
      paymentMethodRaw: draft.paymentMethod == PaymentMethod.transfer
          ? 'transfer'
          : 'cash',
    );
  }

  final String saleGroupId;
  final String productId;
  final int newUnits;
  final int newTotalAmountCup;
  final String paymentMethodRaw;
}

class LossProductStockDto {
  const LossProductStockDto({
    required this.productId,
    required this.productName,
    required this.availableUnits,
    required this.unitCostCup,
    this.oldestBatchNumber,
    this.oldestAgeDays,
    required this.shelfLifeDays,
  });

  final String productId;
  final String productName;
  final int availableUnits;
  final int unitCostCup;
  final int? oldestBatchNumber;
  final int? oldestAgeDays;
  final int shelfLifeDays;

  LossProductStock toDomain() {
    return LossProductStock(
      productId: productId,
      productName: productName,
      availableUnits: availableUnits,
      unitCostCup: unitCostCup,
      oldestBatchNumber: oldestBatchNumber,
      oldestAgeDays: oldestAgeDays,
      shelfLifeDays: shelfLifeDays,
    );
  }
}

class LossContextDto {
  const LossContextDto({
    required this.homeProducts,
    required this.places,
    required this.placeProductsByPointId,
  });

  final List<LossProductStockDto> homeProducts;
  final List<SellingPointDto> places;
  final Map<String, List<LossProductStockDto>> placeProductsByPointId;

  LossContext toDomain() {
    return LossContext(
      homeProducts: homeProducts.map((e) => e.toDomain()).toList(),
      places: places.map((e) => e.toDomain()).toList(),
      placeProductsByPointId: {
        for (final entry in placeProductsByPointId.entries)
          entry.key: entry.value.map((e) => e.toDomain()).toList(),
      },
    );
  }
}

class LossDraftDto {
  const LossDraftDto({
    this.sellingPointId,
    required this.productId,
    required this.units,
    required this.reasonRaw,
  });

  factory LossDraftDto.fromDomain(LossDraft draft) {
    return LossDraftDto(
      sellingPointId: draft.sellingPointId,
      productId: draft.productId,
      units: draft.units,
      reasonRaw: lossReasonToRaw(draft.reason),
    );
  }

  final String? sellingPointId;
  final String productId;
  final int units;
  final String reasonRaw;
}

class RecordedLossDto {
  const RecordedLossDto({
    required this.lossIds,
    required this.settlementIds,
    required this.unitsLost,
    required this.lossCostCup,
    required this.productName,
  });

  factory RecordedLossDto.fromDomain(RecordedLoss loss) {
    return RecordedLossDto(
      lossIds: loss.lossIds,
      settlementIds: loss.settlementIds,
      unitsLost: loss.unitsLost,
      lossCostCup: loss.lossCostCup,
      productName: loss.productName,
    );
  }

  final List<String> lossIds;
  final List<String> settlementIds;
  final int unitsLost;
  final int lossCostCup;
  final String productName;

  RecordedLoss toDomain() {
    return RecordedLoss(
      lossIds: lossIds,
      settlementIds: settlementIds,
      unitsLost: unitsLost,
      lossCostCup: lossCostCup,
      productName: productName,
    );
  }
}
