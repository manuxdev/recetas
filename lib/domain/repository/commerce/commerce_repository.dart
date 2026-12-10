import 'package:recetas/domain/model/commerce/models.dart';

/// Contrato de dominio para ventas en casa, entregas a lugares, cuadres y feed S30.
abstract class CommerceRepository {
  /// Emite una señal cuando se registra o revierte una venta, entrega o cuadre.
  Stream<void> get watchChanges;

  Future<List<SaleBatchOption>> getSaleBatchesForProduct(String productId);

  Future<RecordedSale> recordQuickSale(QuickSaleDraft draft);

  Future<void> undoQuickSale(RecordedSale sale);

  Future<List<SellingPointSummary>> getSellingPointsWithSummary();

  Future<List<PlaceProductOption>> getPlaceProductOptions(
    String sellingPointId,
  );

  Future<RecordedDeliveryResult> recordDelivery({
    required String sellingPointId,
    required List<DeliveryLineDraft> lines,
  });

  Future<SettlementContext?> getSettlementContext(String sellingPointId);

  Future<ClosedSettlementResult> closeSettlement(CloseSettlementDraft draft);

  Future<SalesOverview> getSalesOverview(SalesFeedPeriod period);

  Future<PlaceDetail?> getPlaceDetail(String sellingPointId);

  Future<SellingPointEditData> getSellingPointEditData(String? sellingPointId);

  Future<SellingPoint> saveSellingPoint(SellingPointDraft draft);

  Future<RecordedPlaceReturn> recordPlaceReturn(PlaceReturnDraft draft);

  Future<RecordedMixedSale> recordMixedSale(MixedSaleDraft draft);

  Future<void> undoMixedSale(RecordedMixedSale sale);

  Future<SaleDetail?> getSaleDetail(String saleOrGroupId);

  Future<SaleDetail?> updateSingleProductSale(UpdateSaleDraft draft);

  Future<List<SaleRowBackup>> deleteSaleGroup(String saleGroupId);

  Future<void> restoreSaleRows(List<SaleRowBackup> rows);

  Future<LossContext> getLossContext();

  Future<RecordedLoss> recordLoss(LossDraft draft);

  Future<void> undoLoss(RecordedLoss loss);

  void dispose();
}
