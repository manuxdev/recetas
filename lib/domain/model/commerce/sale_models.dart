/// Método de pago de una venta directa en casa (S31).
enum PaymentMethod { cash, transfer }

/// Modo de precio seleccionado en Vender (S31).
enum SalePriceMode { perUnit, total }

/// Opción de tanda completada disponible para vender de un producto.
class SaleBatchOption {
  const SaleBatchOption({
    required this.batchId,
    required this.batchNumber,
    required this.versionCode,
    required this.completedAt,
    required this.availableAtHome,
    required this.unitCostCup,
    this.totalCostCup = 0,
    this.goodUnits = 1,
  });

  final String batchId;
  final int batchNumber;
  final String versionCode;
  final DateTime completedAt;
  final int availableAtHome;
  final int unitCostCup;
  final int totalCostCup;
  final int goodUnits;
}

/// Tramo asignado al repartir una venta entre tandas FIFO.
class BatchAllocationPart {
  const BatchAllocationPart({
    required this.batchId,
    required this.batchNumber,
    required this.completedAt,
    required this.units,
    required this.unitCostCup,
    this.totalCostCup = 0,
    this.goodUnits = 1,
    this.isUnbackedOversell = false,
  });

  final String batchId;
  final int batchNumber;
  final DateTime completedAt;
  final int units;
  final int unitCostCup;
  final int totalCostCup;
  final int goodUnits;
  final bool isUnbackedOversell;
}

/// Borrador de venta directa en casa para persistir desde S31.
class QuickSaleDraft {
  const QuickSaleDraft({
    required this.productId,
    required this.totalUnits,
    required this.totalAmountCup,
    required this.paymentMethod,
    this.preferredFirstBatchId,
  });

  final String productId;
  final int totalUnits;
  final int totalAmountCup;
  final PaymentMethod paymentMethod;
  final String? preferredFirstBatchId;
}

/// Venta registrada (uno o más tramos FIFO) con datos para Deshacer.
class RecordedSale {
  const RecordedSale({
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
}
