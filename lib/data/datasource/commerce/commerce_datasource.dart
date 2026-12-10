import 'package:recetas/data/model/commerce/models.dart';
import 'package:recetas/domain/model/commerce/models.dart';

/// Contrato de acceso a datos SQLite para ventas, entregas y cuadres.
abstract class CommerceDt {
  Future<List<SaleBatchOptionDto>> fetchSaleBatchesForProduct(String productId);

  Future<RecordedSaleDto> insertQuickSale(QuickSaleDraftDto draft);

  Future<void> deleteSalesByIds(List<String> saleIds);

  Future<List<SellingPointSummaryDto>> fetchSellingPointsWithSummary();

  Future<List<PlaceProductOptionDto>> fetchPlaceProductOptions(
    String sellingPointId,
  );

  Future<RecordedDeliveryResultDto> insertDelivery({
    required String sellingPointId,
    required List<DeliveryLineDraftDto> lines,
  });

  Future<SettlementContextDto?> fetchSettlementContext(String sellingPointId);

  Future<ClosedSettlementResultDto> insertSettlement(
    CloseSettlementDraftDto draft,
  );

  Future<SalesOverviewDto> fetchSalesOverview(SalesFeedPeriod period);

  Future<PlaceDetailDto?> fetchPlaceDetail(String sellingPointId);

  Future<SellingPointEditDataDto> fetchSellingPointEditData(
    String? sellingPointId,
  );

  Future<SellingPointDto> upsertSellingPoint(SellingPointDraftDto draft);

  Future<RecordedPlaceReturnDto> insertPlaceReturn(PlaceReturnDraftDto draft);

  Future<RecordedMixedSaleDto> insertMixedSale(MixedSaleDraftDto draft);

  Future<SaleDetailDto?> fetchSaleDetail(String saleOrGroupId);

  Future<SaleDetailDto?> updateSingleProductSale(UpdateSaleDraftDto draft);

  Future<List<SaleRowBackupDto>> deleteSaleGroup(String saleGroupId);

  Future<void> restoreSaleRows(List<SaleRowBackupDto> rows);

  Future<LossContextDto> fetchLossContext();

  Future<RecordedLossDto> insertLoss(LossDraftDto draft);

  Future<void> undoLoss(RecordedLossDto loss);
}
