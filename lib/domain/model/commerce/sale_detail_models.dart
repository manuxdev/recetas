import 'package:recetas/domain/model/commerce/place_models.dart';
import 'package:recetas/domain/model/commerce/sale_models.dart';

/// Línea de producto dentro de una venta mixta (S32).
class MixedSaleLineDraft {
  const MixedSaleLineDraft({
    required this.productId,
    required this.units,
    required this.amountCup,
  });

  final String productId;
  final int units;
  final int amountCup;
}

/// Borrador para registrar una venta mixta de varios productos (S32).
class MixedSaleDraft {
  const MixedSaleDraft({required this.lines, required this.paymentMethod});

  final List<MixedSaleLineDraft> lines;
  final PaymentMethod paymentMethod;
}

/// Resultado persistido de una venta mixta (S32) con soporte para Deshacer.
class RecordedMixedSale {
  const RecordedMixedSale({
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
}

/// Tramo específico de tanda que respalda una venta (S33).
class SaleBatchSlice {
  const SaleBatchSlice({
    required this.saleId,
    required this.batchId,
    required this.batchNumber,
    required this.versionCode,
    required this.units,
    required this.amountCup,
    required this.unitCostCup,
    required this.batchStartedAt,
  });

  final String saleId;
  final String batchId;
  final int batchNumber;
  final String versionCode;
  final int units;
  final int amountCup;
  final int unitCostCup;
  final DateTime batchStartedAt;
}

/// Producto agrupado dentro del detalle de una venta (S33).
class SaleProductLineDetail {
  const SaleProductLineDetail({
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
  final List<SaleBatchSlice> slices;

  int get unitPriceCup => units > 0 ? (totalAmountCup / units).round() : 0;

  int get profitCup => totalAmountCup - totalCostCup;
}

/// Respaldo completo de una fila en `sales` para restaurar tras Deshacer (S33).
class SaleRowBackup {
  const SaleRowBackup({
    required this.id,
    this.saleGroupId,
    required this.batchId,
    required this.productId,
    required this.unitsSold,
    required this.totalAmountCup,
    required this.paymentMethod,
    required this.soldAt,
  });

  final String id;
  final String? saleGroupId;
  final String batchId;
  final String productId;
  final int unitsSold;
  final int totalAmountCup;
  final PaymentMethod paymentMethod;
  final DateTime soldAt;
}

/// Detalle completo de una venta simple o mixta para S33.
class SaleDetail {
  const SaleDetail({
    required this.saleGroupId,
    required this.isMixed,
    required this.soldAt,
    required this.paymentMethod,
    required this.totalUnits,
    required this.totalAmountCup,
    required this.totalCostCup,
    required this.lines,
    required this.allSaleIds,
  });

  final String saleGroupId;
  final bool isMixed;
  final DateTime soldAt;
  final PaymentMethod paymentMethod;
  final int totalUnits;
  final int totalAmountCup;
  final int totalCostCup;
  final List<SaleProductLineDetail> lines;
  final List<String> allSaleIds;

  int get profitCup => totalAmountCup - totalCostCup;

  int get averageUnitCostCup =>
      totalUnits > 0 ? (totalCostCup / totalUnits).round() : 0;
}

/// Borrador para editar una venta de un solo producto desde S33.
class UpdateSaleDraft {
  const UpdateSaleDraft({
    required this.saleGroupId,
    required this.productId,
    required this.newUnits,
    required this.newTotalAmountCup,
    required this.paymentMethod,
  });

  final String saleGroupId;
  final String productId;
  final int newUnits;
  final int newTotalAmountCup;
  final PaymentMethod paymentMethod;
}

/// Motivos disponibles al anotar una pérdida directa (S34).
enum LossReason { broken, burned, stale, gifted, eaten }

/// Stock de un producto disponible para registrar pérdida en casa o en un lugar (S34).
class LossProductStock {
  const LossProductStock({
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
}

/// Contexto completo de stock para abrir S34 "Pérdida".
class LossContext {
  const LossContext({
    required this.homeProducts,
    required this.places,
    required this.placeProductsByPointId,
  });

  final List<LossProductStock> homeProducts;
  final List<SellingPoint> places;
  final Map<String, List<LossProductStock>> placeProductsByPointId;
}

/// Borrador para registrar una pérdida directa en casa o en un lugar (S34).
class LossDraft {
  const LossDraft({
    this.sellingPointId,
    required this.productId,
    required this.units,
    required this.reason,
  });

  /// `null` indica pérdida en casa; si tiene valor indica pérdida en ese lugar.
  final String? sellingPointId;
  final String productId;
  final int units;
  final LossReason reason;
}

/// Resultado de una pérdida registrada (S34) con IDs para poder deshacer.
class RecordedLoss {
  const RecordedLoss({
    required this.lossIds,
    required this.settlementIds,
    required this.unitsLost,
    required this.lossCostCup,
    required this.productName,
  });

  final List<String> lossIds;
  final List<String> settlementIds;
  final int unitsLost;
  final int lossCostCup;
  final String productName;
}
