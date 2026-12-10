import 'dart:async';

import 'package:recetas/data/datasource/catalog/datasources.dart';
import 'package:recetas/data/model/catalog/models.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';

/// Implementación del repositorio de catálogo delegando mapeo a los DTOs.
class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl(this._datasource);

  final CatalogDt _datasource;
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
  Future<List<ProductWithStock>> getProductsWithHomeStock() async {
    final dtos = await _datasource.fetchProductsWithHomeStock();
    return dtos.map((d) => d.toDomain()).toList();
  }

  @override
  Future<List<RecipeVersionSummary>> getVersionsForProduct(
    String productId,
  ) async {
    final dtos = await _datasource.fetchVersionsForProduct(productId);
    return dtos.map((d) => d.toDomain()).toList();
  }

  @override
  Future<RecipeVersionDetail?> getVersionDetail(String versionId) async {
    final dto = await _datasource.fetchVersionDetail(versionId);
    return dto?.toDomain();
  }

  @override
  Future<List<Supply>> getAllSupplies() async {
    final dtos = await _datasource.fetchAllSupplies();
    return dtos.map((d) => d.toDomain()).toList();
  }

  @override
  Future<ExchangeRate?> getLatestUsdRate() async {
    final dto = await _datasource.fetchLatestUsdRate();
    return dto?.toDomain();
  }

  @override
  Future<RecipeVersionSummary> cloneVersionWithNote({
    required String baseVersionId,
    required String changeNote,
  }) async {
    final dto = await _datasource.cloneVersionWithNote(
      baseVersionId: baseVersionId,
      changeNote: changeNote,
    );
    _notifyChanged();
    return dto.toDomain();
  }

  @override
  Future<double?> getLastPurchaseQuantity(String supplyId) =>
      _datasource.fetchLastPurchaseQuantity(supplyId);

  @override
  Future<SupplyRecipeImpact?> getRecipeImpactForSupply({
    required String supplyId,
    required int newUnitPriceCup,
  }) async {
    final dto = await _datasource.fetchRecipeImpactForSupply(
      supplyId: supplyId,
      newUnitPriceCup: newUnitPriceCup,
    );
    return dto?.toDomain();
  }

  @override
  Future<Supply> createSupply({
    required String name,
    required String buyUnit,
    required int initialPriceCup,
  }) async {
    final dto = await _datasource.insertSupply(
      name: name,
      buyUnit: buyUnit,
      initialPriceCup: initialPriceCup,
    );
    _notifyChanged();
    return dto.toDomain();
  }

  @override
  Future<RecordedSupplyPurchase> recordSupplyPurchase(
    SupplyPurchaseDraft draft,
  ) async {
    final dto = await _datasource.insertSupplyPurchase(
      SupplyPurchaseDraftDto.fromDomain(draft),
    );
    _notifyChanged();
    return dto.toDomain();
  }

  @override
  Future<void> undoSupplyPurchase(RecordedSupplyPurchase record) async {
    await _datasource.revertSupplyPurchase(
      RecordedSupplyPurchaseDto.fromDomain(record),
    );
    _notifyChanged();
  }

  @override
  Future<List<ExchangeRate>> getExchangeRateHistory({int limit = 6}) async {
    final dtos = await _datasource.fetchExchangeRateHistory(limit: limit);
    return dtos.map((e) => e.toDomain()).toList();
  }

  @override
  Future<ExchangeRate> saveExchangeRate(int rateCupPerUsd) async {
    final dto = await _datasource.insertExchangeRate(rateCupPerUsd);
    _notifyChanged();
    return dto.toDomain();
  }

  @override
  Future<List<VersionPricingOption>> getAllVersionPricingOptions() async {
    final dtos = await _datasource.fetchAllVersionPricingOptions();
    return dtos.map((e) => e.toDomain()).toList();
  }

  @override
  Future<void> updateProductDefaultPrice({
    required String productId,
    required int priceCup,
  }) async {
    await _datasource.updateProductDefaultPrice(
      productId: productId,
      priceCup: priceCup,
    );
    _notifyChanged();
  }

  @override
  Future<List<RecipeBookItem>> getRecipeBook() async {
    final dtos = await _datasource.fetchRecipeBook();
    return dtos.map((e) => e.toDomain()).toList();
  }

  @override
  Future<RecipeBookItem?> getRecipeBookItem(String productId) async {
    final dto = await _datasource.fetchRecipeBookItem(productId);
    return dto?.toDomain();
  }

  @override
  Future<Product?> getProductById(String productId) async {
    final dto = await _datasource.fetchProductById(productId);
    return dto?.toDomain();
  }

  @override
  Future<Product> saveProduct(ProductDraft draft) async {
    final dto = await _datasource.upsertProduct(
      ProductDraftDto.fromDomain(draft),
    );
    _notifyChanged();
    return dto.toDomain();
  }

  @override
  Future<VersionFullStats?> getVersionFullStats(String versionId) async {
    final dto = await _datasource.fetchVersionFullStats(versionId);
    return dto?.toDomain();
  }

  @override
  Future<List<VersionFullStats>> getMultipleVersionFullStats(
    List<String> versionIds,
  ) async {
    final dtos = await _datasource.fetchMultipleVersionFullStats(versionIds);
    return dtos.map((e) => e.toDomain()).toList();
  }

  @override
  Future<DeleteRecipeVersionResult> deleteRecipeVersion(
    String versionId,
  ) async {
    final result = await _datasource.deleteRecipeVersion(versionId);
    if (result == DeleteRecipeVersionResult.deleted) {
      _notifyChanged();
    }
    return result;
  }

  @override
  Future<Map<String, Map<String, double>>> getConversionsBySupplyIds(
    List<String> supplyIds,
  ) {
    return _datasource.fetchConversionsBySupplyIds(supplyIds);
  }

  @override
  Future<RecipeVersionSummary> saveRecipeVersion(
    RecipeVersionDraft draft, {
    bool forceNewVersion = false,
  }) async {
    final dto = await _datasource.saveRecipeVersion(
      RecipeVersionDraftDto.fromDomain(draft),
      forceNewVersion: forceNewVersion,
    );
    _notifyChanged();
    return dto.toDomain();
  }

  @override
  Future<SupplyDetail?> getSupplyDetail(String supplyId) async {
    final dto = await _datasource.fetchSupplyDetail(supplyId);
    return dto?.toDomain();
  }

  @override
  Future<Supply> saveSupply(SupplyDraft draft) async {
    final dto = await _datasource.upsertSupply(
      SupplyDraftDto.fromDomain(draft),
    );
    _notifyChanged();
    return dto.toDomain();
  }

  @override
  Future<void> updateSupplyMinStock({
    required String supplyId,
    required double minStock,
  }) async {
    await _datasource.updateSupplyMinStock(
      supplyId: supplyId,
      minStock: minStock,
    );
    _notifyChanged();
  }

  @override
  Future<StockCountResult> recordStockCount(StockCountDraft draft) async {
    final dto = await _datasource.recordStockCount(
      StockCountDraftDto.fromDomain(draft),
    );
    _notifyChanged();
    return dto.toDomain();
  }

  @override
  Future<List<ShoppingListItem>> getShoppingList() async {
    final dtos = await _datasource.fetchShoppingList();
    return dtos.map((e) => e.toDomain()).toList();
  }

  @override
  Future<List<BatchStockPreviewLine>> getBatchStockPreview({
    required String versionId,
    required double multiplier,
  }) async {
    final dtos = await _datasource.fetchBatchStockPreview(
      versionId: versionId,
      multiplier: multiplier,
    );
    return dtos.map((e) => e.toDomain()).toList();
  }

  @override
  Future<Map<String, List<SupplyBatchCapacity>>>
  getAllSupplyBatchCapacities() async {
    final raw = await _datasource.fetchAllSupplyBatchCapacities();
    return {
      for (final entry in raw.entries)
        entry.key: entry.value.map((e) => e.toDomain()).toList(),
    };
  }

  @override
  void dispose() {
    _changesController.close();
  }
}
