import 'package:flutter_test/flutter_test.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/model/dashboard/models.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/dashboard/repositories.dart';
import 'package:recetas/domain/repository/onboarding/repositories.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await resetDI();
    await initializeDI(
      dbFactory: databaseFactoryFfi,
      dbPath: inMemoryDatabasePath,
    );
  });

  tearDown(() async {
    await resetDI();
  });

  test(
    'compra sube almacén, undoSupplyPurchase lo revierte y registra movimiento',
    () async {
      final onboarding = getIt<OnboardingRepository>();
      final catalog = getIt<CatalogRepository>();
      await onboarding.startWithSampleData();

      final before = (await catalog.getSupplyDetail('sup_flour'))!;
      expect(before.supply.stockQuantity, closeTo(4.5, 0.001));

      final purchase = await catalog.recordSupplyPurchase(
        const SupplyPurchaseDraft(
          supplyId: 'sup_flour',
          quantity: 2.5,
          unit: 'lb',
          totalPaidCup: 1500,
        ),
      );
      expect(purchase.previousStock, closeTo(4.5, 0.001));
      expect(purchase.newStock, closeTo(7.0, 0.001));

      final afterBuy = (await catalog.getSupplyDetail('sup_flour'))!;
      expect(afterBuy.supply.stockQuantity, closeTo(7.0, 0.001));
      expect(afterBuy.movements.first.kind, SupplyMovementKind.purchase);
      expect(afterBuy.movements.first.deltaQty, closeTo(2.5, 0.001));

      await catalog.undoSupplyPurchase(purchase);
      final afterUndo = (await catalog.getSupplyDetail('sup_flour'))!;
      expect(afterUndo.supply.stockQuantity, closeTo(4.5, 0.001));
    },
  );

  test(
    'hornear descuenta del almacén convertido a buy_unit, hace clamp a 0 y ajusta en S29',
    () async {
      final onboarding = getIt<OnboardingRepository>();
      final catalog = getIt<CatalogRepository>();
      final batchRepo = getIt<BatchRepository>();
      await onboarding.startEmpty();

      final flour = await catalog.createSupply(
        name: 'Harina',
        buyUnit: 'lb',
        initialPriceCup: 550,
      );
      await catalog.saveSupply(
        SupplyDraft(
          id: flour.id,
          name: flour.name,
          buyUnit: 'lb',
          priceCup: 550,
          minStock: 2.0,
          conversions: const [
            SupplyConversionDraft(recipeUnit: 'taza', unitsPerBuyUnit: 3.5),
          ],
        ),
      );
      final butter = await catalog.createSupply(
        name: 'Manteca',
        buyUnit: 'L',
        initialPriceCup: 2800,
      );
      await catalog.updateSupplyMinStock(supplyId: butter.id, minStock: 1.0);

      // Comprar 3 lb de harina y 0.2 L de manteca (manteca quedará corta para testear clamp >= 0).
      await catalog.recordSupplyPurchase(
        SupplyPurchaseDraft(
          supplyId: flour.id,
          quantity: 3.0,
          unit: 'lb',
          totalPaidCup: 1650,
        ),
      );
      await catalog.recordSupplyPurchase(
        SupplyPurchaseDraft(
          supplyId: butter.id,
          quantity: 0.2,
          unit: 'L',
          totalPaidCup: 560,
        ),
      );

      final prod = await catalog.saveProduct(
        const ProductDraft(
          name: 'Polvorones',
          unitName: 'polvorón',
          shelfLifeDays: 7,
          defaultPriceCup: 100,
        ),
      );
      final ver = await catalog.saveRecipeVersion(
        RecipeVersionDraft(
          productId: prod.id,
          title: 'Clásicos',
          expectedYield: 50,
          ingredients: [
            DraftVersionIngredient(
              supplyId: flour.id,
              quantity: 7.0, // 7 tazas = 2.0 lb exactas
              unit: 'taza',
            ),
            DraftVersionIngredient(
              supplyId: butter.id,
              quantity: 0.5, // supera los 0.2 L actuales
              unit: 'L',
            ),
          ],
          stages: const [
            RecipeStage(
              index: 0,
              name: 'Hornear',
              temperatureNote: '180°',
              minutes: 12,
            ),
          ],
        ),
      );

      // Vista previa de S22
      final preview = await catalog.getBatchStockPreview(
        versionId: ver.id,
        multiplier: 1.0,
      );
      final flourPreview = preview.firstWhere((e) => e.supplyId == flour.id);
      final butterPreview = preview.firstWhere((e) => e.supplyId == butter.id);
      expect(flourPreview.deductBuyUnit, closeTo(2.0, 0.001));
      expect(flourPreview.afterStock, closeTo(1.0, 0.001));
      expect(flourPreview.hasShortage, isFalse);
      expect(butterPreview.hasShortage, isTrue);
      expect(butterPreview.shortageBuyUnit, closeTo(0.3, 0.001));

      // Iniciar horneado (no bloquea aunque falte manteca).
      final batch = await batchRepo.startBakingBatch(
        NewBatchDraft(
          productId: prod.id,
          productName: prod.name,
          versionId: ver.id,
          versionCode: 'v1',
          versionTitle: 'Clásicos',
          batchNumber: 1,
          baseYield: 50,
          expectedUnits: 50,
          ingredients: [
            DraftIngredientLine(
              supplyId: flour.id,
              supplyName: 'Harina',
              baseQuantity: 7.0,
              unit: 'taza',
              buyUnit: 'lb',
              conversionFactorToBuyUnit: 1 / 3.5,
              defaultPriceCup: 550,
              unitPriceCup: 550,
            ),
            DraftIngredientLine(
              supplyId: butter.id,
              supplyName: 'Manteca',
              baseQuantity: 0.5,
              unit: 'L',
              buyUnit: 'L',
              conversionFactorToBuyUnit: 1.0,
              defaultPriceCup: 2800,
              unitPriceCup: 2800,
            ),
          ],
          stages: const [
            RecipeStage(
              index: 0,
              name: 'Hornear',
              temperatureNote: '180°',
              minutes: 12,
            ),
          ],
        ),
      );

      final afterBakeFlour = (await catalog.getSupplyDetail(flour.id))!;
      final afterBakeButter = (await catalog.getSupplyDetail(butter.id))!;
      expect(afterBakeFlour.supply.stockQuantity, closeTo(1.0, 0.001));
      expect(afterBakeButter.supply.stockQuantity, 0.0); // clamp >= 0
      expect(afterBakeFlour.movements.first.kind, SupplyMovementKind.batchUse);

      // Ambos quedaron bajo mínimo -> aparecen en S54 Para comprar.
      final shopping = await catalog.getShoppingList();
      expect(
        shopping.map((e) => e.supplyId),
        containsAll([flour.id, butter.id]),
      );

      // En S29: usamos 1.75 tazas menos de harina (-0.5 lb) -> vuelve +0.5 lb al almacén (1.0 -> 1.5 lb).
      await batchRepo.saveBatchEvents(
        batchId: batch.id,
        events: [
          BatchEventDraft(
            kind: BatchEventKind.ingredientDelta,
            supplyId: flour.id,
            supplyName: 'Harina',
            unit: 'taza',
            deltaValue: -1.75,
            costDeltaCup: -275,
            unitsDelta: 0,
          ),
        ],
      );
      final afterAdjust = (await catalog.getSupplyDetail(flour.id))!;
      expect(afterAdjust.supply.stockQuantity, closeTo(1.5, 0.001));
      expect(afterAdjust.movements.first.kind, SupplyMovementKind.batchAdjust);
    },
  );

  test(
    'conteo con pérdida (count_loss) reduce Ganancia real en Dashboard',
    () async {
      final onboarding = getIt<OnboardingRepository>();
      final catalog = getIt<CatalogRepository>();
      final dashboard = getIt<DashboardRepository>();
      await onboarding.startWithSampleData();

      final beforeSnap = await dashboard.loadSnapshot(DashboardPeriod.week);

      final result = await catalog.recordStockCount(
        const StockCountDraft(
          supplyId: 'sup_flour',
          actualQuantity: 2.5, // faltan 2.0 lb * 550 = 1.100 CUP
          reason: StockCountReason.spoiledOrSpilled,
        ),
      );
      expect(result.kind, SupplyMovementKind.countLoss);
      expect(result.costImpactCup, 1100);

      final afterSnap = await dashboard.loadSnapshot(DashboardPeriod.week);
      expect(afterSnap.realProfitCup, beforeSnap.realProfitCup - 1100);
    },
  );
}
