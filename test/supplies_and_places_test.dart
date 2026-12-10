import 'package:flutter_test/flutter_test.dart';
import 'package:recetas/data/datasource/local/datasources.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/model/commerce/models.dart';
import 'package:recetas/domain/model/dashboard/models.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/commerce/repositories.dart';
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
    'S51 detalle de insumo devuelve historial de compras, recetas y equivalencias',
    () async {
      final onboarding = getIt<OnboardingRepository>();
      final catalog = getIt<CatalogRepository>();
      await onboarding.startWithSampleData();

      final detail = await catalog.getSupplyDetail('sup_flour');
      expect(detail, isNotNull);
      expect(detail!.supply.name, 'Harina');
      expect(detail.purchases.length, greaterThanOrEqualTo(4));
      expect(detail.usedInRecipes.length, greaterThanOrEqualTo(3));
      expect(
        detail.conversions.map((c) => c.recipeUnit),
        containsAll(['taza', 'g']),
      );
    },
  );

  test(
    'S52 crear y editar insumo guarda equivalencias y preserva previousPriceCup',
    () async {
      final onboarding = getIt<OnboardingRepository>();
      final catalog = getIt<CatalogRepository>();
      await onboarding.startWithSampleData();

      final created = await catalog.saveSupply(
        const SupplyDraft(
          name: 'Cacao',
          buyUnit: 'kg',
          priceCup: 2400,
          conversions: [
            SupplyConversionDraft(recipeUnit: 'taza', unitsPerBuyUnit: 8.0),
          ],
        ),
      );
      expect(created.name, 'Cacao');
      expect(created.buyUnit, 'kg');
      expect(created.lastPriceCup, 2400);

      final updated = await catalog.saveSupply(
        SupplyDraft(
          id: created.id,
          name: 'Cacao amargo',
          buyUnit: 'kg',
          priceCup: 2600,
          conversions: const [
            SupplyConversionDraft(recipeUnit: 'taza', unitsPerBuyUnit: 8.5),
            SupplyConversionDraft(recipeUnit: 'g', unitsPerBuyUnit: 1000.0),
          ],
        ),
      );
      expect(updated.name, 'Cacao amargo');
      expect(updated.lastPriceCup, 2600);
      expect(updated.previousPriceCup, 2400);

      final detailAfter = await catalog.getSupplyDetail(created.id);
      expect(detailAfter, isNotNull);
      expect(detailAfter!.conversions.length, 2);
      expect(
        detailAfter.conversions
            .firstWhere((c) => c.recipeUnit == 'taza')
            .unitsPerBuyUnit,
        8.5,
      );
    },
  );

  test(
    'S61 crear y editar lugar guarda precios personalizados usados en S63',
    () async {
      final onboarding = getIt<OnboardingRepository>();
      final commerce = getIt<CommerceRepository>();
      await onboarding.startWithSampleData();

      final created = await commerce.saveSellingPoint(
        const SellingPointDraft(
          name: 'Kiosco Central',
          iconKey: 'storefront',
          phone: '+53 5555 1234',
          paysOnDelivery: true,
          productPrices: {'prod_polvorones': 125, 'prod_panque': 210},
        ),
      );
      expect(created.name, 'Kiosco Central');
      expect(created.paysOnDelivery, isTrue);

      final options = await commerce.getPlaceProductOptions(created.id);
      final polOption = options.firstWhere(
        (o) => o.productId == 'prod_polvorones',
      );
      expect(polOption.placeUnitPriceCup, 125);

      final edited = await commerce.saveSellingPoint(
        SellingPointDraft(
          id: created.id,
          name: 'Kiosco Parque',
          iconKey: 'cottage',
          phone: null,
          paysOnDelivery: false,
          productPrices: const {'prod_polvorones': 130},
        ),
      );
      expect(edited.name, 'Kiosco Parque');
      expect(edited.paysOnDelivery, isFalse);

      final optionsAfter = await commerce.getPlaceProductOptions(created.id);
      expect(
        optionsAfter
            .firstWhere((o) => o.productId == 'prod_polvorones')
            .placeUnitPriceCup,
        130,
      );
    },
  );

  test(
    'S62 detecta unidades viejas en Bodega de Marta e historial de cuadres en La Esquina',
    () async {
      final onboarding = getIt<OnboardingRepository>();
      final commerce = getIt<CommerceRepository>();
      await onboarding.startWithSampleData();

      final marta = await commerce.getPlaceDetail('sp_marta');
      expect(marta, isNotNull);
      expect(marta!.summary.hasOldUnits, isTrue);
      expect(marta.currentUnits.single.unitsThere, 8);
      expect(marta.currentUnits.single.isAging, isTrue);

      final esquina = await commerce.getPlaceDetail('sp_esquina');
      expect(esquina, isNotNull);
      expect(esquina!.settlementHistory, isNotEmpty);
      expect(esquina.settlementHistory.first.unitsSold, 20);
    },
  );

  test(
    'S65 traer de vuelta actualiza unidades en lugar, devuelve stock a casa y descuenta pérdida una sola vez',
    () async {
      final onboarding = getIt<OnboardingRepository>();
      final catalog = getIt<CatalogRepository>();
      final commerce = getIt<CommerceRepository>();
      final dashboard = getIt<DashboardRepository>();
      final localDb = getIt<LocalDatabaseDt>();

      await onboarding.startWithSampleData();

      final snapBefore = await dashboard.loadSnapshot(DashboardPeriod.week);
      final homeBefore = (await catalog.getProductsWithHomeStock())
          .firstWhere((p) => p.product.id == 'prod_panque')
          .availableAtHome;

      final result = await commerce.recordPlaceReturn(
        const PlaceReturnDraft(
          sellingPointId: 'sp_marta',
          lines: [
            PlaceReturnLineDraft(
              productId: 'prod_panque',
              unitsReturned: 5,
              unitsLost: 2,
            ),
          ],
        ),
      );

      expect(result.totalReturnedUnits, 5);
      expect(result.totalLostUnits, 2);
      expect(result.lossCostCup, greaterThan(0));

      final martaAfter = await commerce.getPlaceDetail('sp_marta');
      expect(martaAfter, isNotNull);
      expect(martaAfter!.summary.unitsThere, 1);
      expect(martaAfter.summary.amountOwedCup, 0);

      final homeAfter = (await catalog.getProductsWithHomeStock())
          .firstWhere((p) => p.product.id == 'prod_panque')
          .availableAtHome;
      expect(homeAfter, homeBefore + 5);

      final lossRows = await localDb.db.query(
        'losses',
        where: 'selling_point_id = ?',
        whereArgs: ['sp_marta'],
      );
      expect(lossRows.length, 1);
      expect((lossRows.first['units_lost']! as num).toInt(), 2);

      // La pérdida se descuenta exactamente una vez en Ganancia real (sin doble conteo).
      final snapAfter = await dashboard.loadSnapshot(DashboardPeriod.week);
      expect(
        snapAfter.realProfitCup,
        snapBefore.realProfitCup - result.lossCostCup,
      );
    },
  );
}
