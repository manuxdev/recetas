import 'package:recetas/data/model/catalog/models.dart';
import 'package:recetas/domain/model/catalog/models.dart'
    show DeleteRecipeVersionResult;

/// Contrato de acceso a datos de catálogo en almacenamiento local.
abstract class CatalogDt {
  Future<List<ProductWithStockDto>> fetchProductsWithHomeStock();

  Future<List<RecipeVersionSummaryDto>> fetchVersionsForProduct(
    String productId,
  );

  Future<RecipeVersionDetailDto?> fetchVersionDetail(String versionId);

  Future<List<SupplyDto>> fetchAllSupplies();

  Future<ExchangeRateDto?> fetchLatestUsdRate();

  Future<RecipeVersionSummaryDto> cloneVersionWithNote({
    required String baseVersionId,
    required String changeNote,
  });

  Future<double?> fetchLastPurchaseQuantity(String supplyId);

  Future<SupplyRecipeImpactDto?> fetchRecipeImpactForSupply({
    required String supplyId,
    required int newUnitPriceCup,
  });

  Future<SupplyDto> insertSupply({
    required String name,
    required String buyUnit,
    required int initialPriceCup,
  });

  Future<RecordedSupplyPurchaseDto> insertSupplyPurchase(
    SupplyPurchaseDraftDto draft,
  );

  Future<void> revertSupplyPurchase(RecordedSupplyPurchaseDto record);

  Future<List<ExchangeRateDto>> fetchExchangeRateHistory({int limit = 6});

  Future<ExchangeRateDto> insertExchangeRate(int rateCupPerUsd);

  Future<List<VersionPricingOptionDto>> fetchAllVersionPricingOptions();

  Future<void> updateProductDefaultPrice({
    required String productId,
    required int priceCup,
  });

  Future<List<RecipeBookItemDto>> fetchRecipeBook();

  Future<RecipeBookItemDto?> fetchRecipeBookItem(String productId);

  Future<ProductDto?> fetchProductById(String productId);

  Future<ProductDto> upsertProduct(ProductDraftDto draft);

  Future<VersionFullStatsDto?> fetchVersionFullStats(String versionId);

  Future<List<VersionFullStatsDto>> fetchMultipleVersionFullStats(
    List<String> versionIds,
  );

  Future<RecipeVersionSummaryDto> saveRecipeVersion(
    RecipeVersionDraftDto draft, {
    bool forceNewVersion = false,
  });

  /// Borra versión si no tiene tandas y no es la última del producto.
  Future<DeleteRecipeVersionResult> deleteRecipeVersion(String versionId);

  /// Equivalencias ligeras por insumo: `recipeUnit → unitsPerBuyUnit`.
  Future<Map<String, Map<String, double>>> fetchConversionsBySupplyIds(
    List<String> supplyIds,
  );

  Future<SupplyDetailDto?> fetchSupplyDetail(String supplyId);

  Future<SupplyDto> upsertSupply(SupplyDraftDto draft);

  Future<void> updateSupplyMinStock({
    required String supplyId,
    required double minStock,
  });

  Future<StockCountResultDto> recordStockCount(StockCountDraftDto draft);

  Future<List<ShoppingListItemDto>> fetchShoppingList();

  Future<List<BatchStockPreviewLineDto>> fetchBatchStockPreview({
    required String versionId,
    required double multiplier,
  });

  Future<Map<String, List<SupplyBatchCapacityDto>>>
  fetchAllSupplyBatchCapacities();
}
