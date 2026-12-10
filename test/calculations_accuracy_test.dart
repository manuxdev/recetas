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

  group('SupplyCostMath & Conversiones', () {
    test('misma unidad conserva factor 1 y calcula costo exacto', () {
      expect(
        SupplyCostMath.toBuyUnitFactor(recipeUnit: 'lb', buyUnit: 'lb'),
        1.0,
      );
      expect(
        SupplyCostMath.lineCostCup(
          quantity: 2.5,
          recipeUnit: 'lb',
          buyUnit: 'lb',
          buyUnitPriceCup: 550,
        ),
        1375,
      );
    });

    test('conversiones estándar g/oz/kg ↔ lb y ml ↔ L son precisas', () {
      final gramsInLb = SupplyCostMath.quantityInBuyUnit(
        quantity: 227,
        recipeUnit: 'g',
        buyUnit: 'lb',
      );
      expect(gramsInLb, closeTo(0.5, 0.002));

      final kgToLb = SupplyCostMath.quantityInBuyUnit(
        quantity: 1,
        recipeUnit: 'kg',
        buyUnit: 'lb',
      );
      expect(kgToLb, closeTo(2.20462, 0.001));

      final ozToLb = SupplyCostMath.quantityInBuyUnit(
        quantity: 8,
        recipeUnit: 'oz',
        buyUnit: 'lb',
      );
      expect(ozToLb, closeTo(0.5, 0.001));

      final mlToLiter = SupplyCostMath.quantityInBuyUnit(
        quantity: 250,
        recipeUnit: 'ml',
        buyUnit: 'L',
      );
      expect(mlToLiter, closeTo(0.25, 0.001));
    });

    test('500 g con precio por lb no se cobran como 500 lb', () {
      // Precio 454 CUP/lb ⇒ 1 g ≈ 1 CUP; 500 g ≈ 500 CUP (no 227 000).
      final cost = SupplyCostMath.lineCostCup(
        quantity: 500,
        recipeUnit: 'g',
        buyUnit: 'lb',
        buyUnitPriceCup: 454,
      );
      expect(cost, closeTo(500, 2));
    });

    test('250 ml con precio por L convierte a fracción de litro', () {
      final cost = SupplyCostMath.lineCostCup(
        quantity: 250,
        recipeUnit: 'ml',
        buyUnit: 'L',
        buyUnitPriceCup: 400,
      );
      expect(cost, 100);
    });

    test('compra en g: receta en lb/oz convierte correctamente', () {
      expect(
        SupplyCostMath.lineCostCup(
          quantity: 1,
          recipeUnit: 'lb',
          buyUnit: 'g',
          buyUnitPriceCup: 1,
        ),
        454,
      );
      expect(
        SupplyCostMath.lineCostCup(
          quantity: 2,
          recipeUnit: 'oz',
          buyUnit: 'g',
          buyUnitPriceCup: 1,
        ),
        closeTo(57, 1),
      );
      expect(
        UnitConverter.buyUnits,
        containsAll(['g', 'ml', 'oz']),
      );
      expect(
        UnitConverter.recipeUnits,
        containsAll(['g', 'ml', 'oz']),
      );
    });

    test('conversión personalizada tiene prioridad sobre tabla estándar', () {
      // Harina: 1 lb = 3.5 tazas, 1 lb = 454 g exacta del usuario.
      final custom = {'taza': 3.5, 'g': 454.0};

      expect(
        SupplyCostMath.quantityInBuyUnit(
          quantity: 7,
          recipeUnit: 'taza',
          buyUnit: 'lb',
          customConversions: custom,
        ),
        closeTo(2.0, 0.0001),
      );
      expect(
        SupplyCostMath.lineCostCup(
          quantity: 7,
          recipeUnit: 'taza',
          buyUnit: 'lb',
          buyUnitPriceCup: 550,
          customConversions: custom,
        ),
        1100,
      );
    });
  });

  group('BatchCostMath & PriceMath', () {
    test('proportionalCostCup evita deriva al dividir tanda en partes', () {
      // Tanda de 1000 CUP entre 3 unidades buenas = 333.333... c/u.
      final one = BatchCostMath.proportionalCostCup(
        units: 1,
        totalCostCup: 1000,
        goodUnits: 3,
      );
      final two = BatchCostMath.proportionalCostCup(
        units: 2,
        totalCostCup: 1000,
        goodUnits: 3,
      );
      final allThree = BatchCostMath.proportionalCostCup(
        units: 3,
        totalCostCup: 1000,
        goodUnits: 3,
      );
      expect(one, 333);
      expect(two, 667);
      expect(one + two, 1000);
      expect(allThree, 1000);
    });

    test('maneja goodUnits <= 0 de forma segura sin división por cero', () {
      expect(BatchCostMath.unitCostCup(totalCostCup: 500, goodUnits: 0), 0);
      expect(
        BatchCostMath.proportionalCostCup(
          units: 4,
          totalCostCup: 500,
          goodUnits: 0,
        ),
        0,
      );
    });

    test('PriceMath redondea a múltiplos de 5 correctamente', () {
      expect(PriceMath.roundToFiveNearest(142), 140);
      expect(PriceMath.roundToFiveNearest(143), 145);
      expect(PriceMath.roundToFiveCeil(141), 145);
      expect(PriceMath.roundToFiveCeil(140), 140);
    });
  });

  group('Integración SQLite: consistencia S13/S53 e invariantes de Reportes', () {
    test(
      'S13 Calculadora y S53 Impacto aplican conversiones personalizadas exactamente igual',
      () async {
        final onboarding = getIt<OnboardingRepository>();
        final catalog = getIt<CatalogRepository>();
        await onboarding.startEmpty();

        final sugar = await catalog.createSupply(
          name: 'Azúcar',
          buyUnit: 'lb',
          initialPriceCup: 480,
        );
        await catalog.saveSupply(
          SupplyDraft(
            id: sugar.id,
            name: sugar.name,
            buyUnit: sugar.buyUnit,
            priceCup: 480,
            conversions: const [
              SupplyConversionDraft(recipeUnit: 'taza', unitsPerBuyUnit: 2.0),
            ],
          ),
        );

        final prod = await catalog.saveProduct(
          const ProductDraft(
            name: 'Galletas',
            unitName: 'galleta',
            shelfLifeDays: 5,
            defaultPriceCup: 150,
          ),
        );

        final savedVer = await catalog.saveRecipeVersion(
          RecipeVersionDraft(
            productId: prod.id,
            title: 'Base',
            expectedYield: 10,
            ingredients: [
              DraftVersionIngredient(
                supplyId: sugar.id,
                quantity: 4,
                unit: 'taza', // 4 tazas = 2 lb = 960 CUP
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

        final options = await catalog.getAllVersionPricingOptions();
        final opt = options.firstWhere((o) => o.versionId == savedVer.id);
        // 960 ingredientes + 210 extras estimados = 1170 total / 10 unidades = 117 c/u
        expect(opt.todayBatchCostCup, 1170);
        expect(opt.todayUnitCostCup, 117);

        // Si sube el azúcar a 600 CUP/lb: 2 lb = 1200 + 210 extras = 1410 / 10 = 141 c/u.
        final impact = await catalog.getRecipeImpactForSupply(
          supplyId: sugar.id,
          newUnitPriceCup: 600,
        );
        expect(impact, isNotNull);
        expect(impact!.currentUnitCostCup, 117);
        expect(impact.projectedUnitCostCup, 141);
      },
    );

    test(
      'sum(byProduct) == realProfitCup y sum(byPlace) == realProfitCup incluyendo mermas de almacén',
      () async {
        final onboarding = getIt<OnboardingRepository>();
        final dashboard = getIt<DashboardRepository>();
        final catalog = getIt<CatalogRepository>();

        await onboarding.startWithSampleData();

        // Registrar también una merma en almacén (count_loss) para verificar su impacto contable.
        await catalog.recordStockCount(
          const StockCountDraft(
            supplyId: 'sup_flour',
            actualQuantity: 3.5, // antes 4.5 -> falta 1.0 lb * 550 = 550 CUP
            reason: StockCountReason.spoiledOrSpilled,
          ),
        );

        for (final period in [ReportPeriod.week, ReportPeriod.month]) {
          final report = await dashboard.loadReports(period);
          final prodSum = report.byProduct.fold<int>(
            0,
            (s, r) => s + r.profitCup,
          );
          final placeSum = report.byPlace.fold<int>(
            0,
            (s, r) => s + r.profitCup,
          );

          expect(
            prodSum,
            report.realProfitCup,
            reason: 'byProduct debe cuadrar exacto en $period',
          );
          expect(
            placeSum,
            report.realProfitCup,
            reason: 'byPlace debe cuadrar exacto en $period',
          );
          expect(
            report.byProduct.any((r) => r.isLossSummary && r.profitCup < 0),
            isTrue,
          );
        }
      },
    );
  });

  group('recalculateBatchCost', () {
    test('corrige tanda con 500 g cobrados como 500 lb', () async {
      final catalog = getIt<CatalogRepository>();
      final batchRepo = getIt<BatchRepository>();

      final flour = await catalog.createSupply(
        name: 'Harina',
        buyUnit: 'lb',
        initialPriceCup: 454,
      );
      final prod = await catalog.saveProduct(
        const ProductDraft(
          name: 'Galletas',
          unitName: 'galleta',
          shelfLifeDays: 5,
          defaultPriceCup: 50,
        ),
      );
      final ver = await catalog.saveRecipeVersion(
        RecipeVersionDraft(
          productId: prod.id,
          title: 'Base',
          expectedYield: 20,
          ingredients: [
            DraftVersionIngredient(
              supplyId: flour.id,
              quantity: 500,
              unit: 'g',
            ),
          ],
          stages: const [
            RecipeStage(
              index: 0,
              name: 'Hornear',
              temperatureNote: '180°',
              minutes: 10,
            ),
          ],
        ),
      );

      // Simula el bug: factor 1 → 500 g × 454 CUP/lb = 227 000.
      final inflated = await batchRepo.startBakingBatch(
        NewBatchDraft(
          productId: prod.id,
          productName: prod.name,
          versionId: ver.id,
          versionCode: 'v1',
          versionTitle: 'Base',
          batchNumber: 1,
          baseYield: 20,
          expectedUnits: 20,
          ingredients: [
            DraftIngredientLine(
              supplyId: flour.id,
              supplyName: flour.name,
              baseQuantity: 500,
              unit: 'g',
              buyUnit: 'lb',
              conversionFactorToBuyUnit: 1.0,
              defaultPriceCup: 454,
              unitPriceCup: 454,
            ),
          ],
          stages: const [
            RecipeStage(
              index: 0,
              name: 'Hornear',
              temperatureNote: '180°',
              minutes: 10,
            ),
          ],
          extraCosts: const [],
        ),
      );
      expect(inflated.ingredientsCostCup, 227000);

      final fixed = await batchRepo.recalculateBatchCost(inflated.id);
      expect(fixed, isNotNull);
      // 500 g ≈ 500/454 lb × 454 CUP ≈ 500 CUP.
      expect(fixed!.batch.ingredientsCostCup, closeTo(500, 2));
      expect(fixed.batch.totalCostCup, closeTo(500, 2));
    });
  });
}
