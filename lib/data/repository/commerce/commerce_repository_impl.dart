import 'dart:async';

import 'package:recetas/data/datasource/commerce/datasources.dart';
import 'package:recetas/data/model/commerce/models.dart';
import 'package:recetas/domain/model/commerce/models.dart';
import 'package:recetas/domain/repository/commerce/repositories.dart';

/// Implementación del repositorio comercial con notificación reactiva síncrona.
class CommerceRepositoryImpl implements CommerceRepository {
  CommerceRepositoryImpl(this._datasource);

  final CommerceDt _datasource;
  final StreamController<void> _changesController =
      StreamController<void>.broadcast(sync: true);

  @override
  Stream<void> get watchChanges => _changesController.stream;

  void _notifyChanged() {
    if (!_changesController.isClosed) {
      _changesController.add(null);
    }
  }

  @override
  Future<List<SaleBatchOption>> getSaleBatchesForProduct(
    String productId,
  ) async {
    final dtos = await _datasource.fetchSaleBatchesForProduct(productId);
    return dtos.map((e) => e.toDomain()).toList();
  }

  @override
  Future<RecordedSale> recordQuickSale(QuickSaleDraft draft) async {
    final dto = await _datasource.insertQuickSale(
      QuickSaleDraftDto.fromDomain(draft),
    );
    _notifyChanged();
    return dto.toDomain();
  }

  @override
  Future<void> undoQuickSale(RecordedSale sale) async {
    await _datasource.deleteSalesByIds(sale.saleIds);
    _notifyChanged();
  }

  @override
  Future<List<SellingPointSummary>> getSellingPointsWithSummary() async {
    final dtos = await _datasource.fetchSellingPointsWithSummary();
    return dtos.map((e) => e.toDomain()).toList();
  }

  @override
  Future<List<PlaceProductOption>> getPlaceProductOptions(
    String sellingPointId,
  ) async {
    final dtos = await _datasource.fetchPlaceProductOptions(sellingPointId);
    return dtos.map((e) => e.toDomain()).toList();
  }

  @override
  Future<RecordedDeliveryResult> recordDelivery({
    required String sellingPointId,
    required List<DeliveryLineDraft> lines,
  }) async {
    final dto = await _datasource.insertDelivery(
      sellingPointId: sellingPointId,
      lines: lines.map(DeliveryLineDraftDto.fromDomain).toList(),
    );
    _notifyChanged();
    return dto.toDomain();
  }

  @override
  Future<SettlementContext?> getSettlementContext(String sellingPointId) async {
    final dto = await _datasource.fetchSettlementContext(sellingPointId);
    return dto?.toDomain();
  }

  @override
  Future<ClosedSettlementResult> closeSettlement(
    CloseSettlementDraft draft,
  ) async {
    final dto = await _datasource.insertSettlement(
      CloseSettlementDraftDto.fromDomain(draft),
    );
    _notifyChanged();
    return dto.toDomain();
  }

  @override
  Future<SalesOverview> getSalesOverview(SalesFeedPeriod period) async {
    final dto = await _datasource.fetchSalesOverview(period);
    return dto.toDomain();
  }

  @override
  Future<PlaceDetail?> getPlaceDetail(String sellingPointId) async {
    final dto = await _datasource.fetchPlaceDetail(sellingPointId);
    return dto?.toDomain();
  }

  @override
  Future<SellingPointEditData> getSellingPointEditData(
    String? sellingPointId,
  ) async {
    final dto = await _datasource.fetchSellingPointEditData(sellingPointId);
    return dto.toDomain();
  }

  @override
  Future<SellingPoint> saveSellingPoint(SellingPointDraft draft) async {
    final dto = await _datasource.upsertSellingPoint(
      SellingPointDraftDto.fromDomain(draft),
    );
    _notifyChanged();
    return dto.toDomain();
  }

  @override
  Future<RecordedPlaceReturn> recordPlaceReturn(PlaceReturnDraft draft) async {
    final dto = await _datasource.insertPlaceReturn(
      PlaceReturnDraftDto.fromDomain(draft),
    );
    _notifyChanged();
    return dto.toDomain();
  }

  @override
  Future<RecordedMixedSale> recordMixedSale(MixedSaleDraft draft) async {
    final dto = await _datasource.insertMixedSale(
      MixedSaleDraftDto.fromDomain(draft),
    );
    _notifyChanged();
    return dto.toDomain();
  }

  @override
  Future<void> undoMixedSale(RecordedMixedSale sale) async {
    await _datasource.deleteSalesByIds(sale.saleIds);
    _notifyChanged();
  }

  @override
  Future<SaleDetail?> getSaleDetail(String saleOrGroupId) async {
    final dto = await _datasource.fetchSaleDetail(saleOrGroupId);
    return dto?.toDomain();
  }

  @override
  Future<SaleDetail?> updateSingleProductSale(UpdateSaleDraft draft) async {
    final dto = await _datasource.updateSingleProductSale(
      UpdateSaleDraftDto.fromDomain(draft),
    );
    _notifyChanged();
    return dto?.toDomain();
  }

  @override
  Future<List<SaleRowBackup>> deleteSaleGroup(String saleGroupId) async {
    final rows = await _datasource.deleteSaleGroup(saleGroupId);
    _notifyChanged();
    return rows.map((e) => e.toDomain()).toList();
  }

  @override
  Future<void> restoreSaleRows(List<SaleRowBackup> rows) async {
    await _datasource.restoreSaleRows(
      rows.map(SaleRowBackupDto.fromDomain).toList(),
    );
    _notifyChanged();
  }

  @override
  Future<LossContext> getLossContext() async {
    final dto = await _datasource.fetchLossContext();
    return dto.toDomain();
  }

  @override
  Future<RecordedLoss> recordLoss(LossDraft draft) async {
    final dto = await _datasource.insertLoss(LossDraftDto.fromDomain(draft));
    _notifyChanged();
    return dto.toDomain();
  }

  @override
  Future<void> undoLoss(RecordedLoss loss) async {
    await _datasource.undoLoss(RecordedLossDto.fromDomain(loss));
    _notifyChanged();
  }

  @override
  void dispose() {
    _changesController.close();
  }
}
