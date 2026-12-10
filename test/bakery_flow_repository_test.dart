import 'package:flutter_test/flutter_test.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/domain/model/dashboard/models.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/model/commerce/models.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/commerce/repositories.dart';
import 'package:recetas/domain/repository/dashboard/repositories.dart';
import 'package:recetas/domain/repository/onboarding/repositories.dart';
import 'package:recetas/ui/base/base.dart';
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
    'semilla de ejemplo calcula Ganancia real, Bolsillo, En la calle, Por cobrar y descarte de avisos',
    () async {
      final onboarding = getIt<OnboardingRepository>();
      final dashboard = getIt<DashboardRepository>();

      await onboarding.startWithSampleData();

      final week = await dashboard.loadSnapshot(DashboardPeriod.week);
      expect(week.hasAnyBatches, isTrue);
      expect(week.realProfitCup, greaterThan(0));
      expect(week.pocketCup, lessThan(0));
      expect(week.pocketTone, PocketTone.stockInvestment);
      expect(week.unitsOnStreet, 32);
      expect(week.amountOwedCup, 1800);
      expect(week.alerts, isNotEmpty);

      final firstAlertKey = week.alerts.first.key;
      await dashboard.dismissAlert(firstAlertKey);
      final afterDismiss = await dashboard.loadSnapshot(DashboardPeriod.week);
      expect(afterDismiss.alerts.any((a) => a.key == firstAlertKey), isFalse);

      final month = await dashboard.loadSnapshot(DashboardPeriod.month);
      expect(month.realProfitCup, greaterThan(week.realProfitCup));
      expect(month.pocketCup, greaterThan(0));
    },
  );

  test(
    'flujo completo de horneado congela precios, avanza etapas, guarda QC y clona versión',
    () async {
      final onboarding = getIt<OnboardingRepository>();
      final catalog = getIt<CatalogRepository>();
      final batchRepo = getIt<BatchRepository>();

      await onboarding.startWithSampleData();

      final versions = await catalog.getVersionsForProduct('prod_polvorones');
      expect(versions, isNotEmpty);
      expect(versions.first.lastMissedNote, 'azúcar');

      final detail = await catalog.getVersionDetail(versions.first.id);
      expect(detail, isNotNull);

      final draft = buildBatchDraftFromDetail(detail!).copyWith(
        expectedUnits: 100,
        extraCosts: const [
          BatchExtraCost(id: 'gas', label: 'Gas', amountCup: 150),
        ],
      );

      final started = await batchRepo.startBakingBatch(draft);
      expect(started.status, BatchStatus.baking);
      expect(started.currentStageIndex, 0);

      // Avanzar etapa 1 -> etapa 2 (force: el test no espera el temporizador)
      final stage2 = await batchRepo.completeCurrentStage(
        started.id,
        force: true,
      );
      expect(stage2!.status, BatchStatus.baking);
      expect(stage2.currentStageIndex, 1);

      // Terminar etapa 2 -> pendiente de control de calidad
      final pendingQc = await batchRepo.completeCurrentStage(
        started.id,
        force: true,
      );
      expect(pendingQc!.status, BatchStatus.pendingQc);

      // Guardar control de calidad con 94 buenas y 6 defectuosas
      final completed = await batchRepo.saveQualityCheck(
        batchId: started.id,
        check: QualityCheck(
          goodUnits: 94,
          defectiveUnits: 6,
          rating: 5,
          likedTags: const ['Sabor', 'Dorado'],
          missedTags: const ['Azúcar'],
          nextChangeNote: 'Más azúcar',
          hasPhoto: true,
          createdAt: DateTime.now(),
        ),
      );
      expect(completed!.status, BatchStatus.completed);
      expect(completed.goodUnits, 94);
      expect(completed.unitCostCup, (completed.totalCostCup / 94).round());

      // Clonar nueva versión con el cambio sugerido
      final cloned = await catalog.cloneVersionWithNote(
        baseVersionId: detail.summary.id,
        changeNote: 'Más azúcar',
      );
      expect(cloned.title, 'Más azúcar');
      expect(cloned.code, 'v4');
    },
  );

  test(
    'Ya lo hice: tanda completed escala receta, descuenta almacén y se puede vender',
    () async {
      final onboarding = getIt<OnboardingRepository>();
      final catalog = getIt<CatalogRepository>();
      final batchRepo = getIt<BatchRepository>();
      final commerce = getIt<CommerceRepository>();
      await onboarding.startEmpty();

      final flour = await catalog.createSupply(
        name: 'Harina',
        buyUnit: 'lb',
        initialPriceCup: 500,
      );
      await catalog.recordSupplyPurchase(
        SupplyPurchaseDraft(
          supplyId: flour.id,
          quantity: 10.0,
          unit: 'lb',
          totalPaidCup: 5000,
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
          title: 'Base',
          expectedYield: 20,
          ingredients: [
            DraftVersionIngredient(
              supplyId: flour.id,
              quantity: 2.0,
              unit: 'lb',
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

      final detail = await catalog.getVersionDetail(ver.id);
      expect(detail, isNotNull);

      // 100 unidades ⇒ ×5 sobre rendimiento 20 ⇒ 10 lb de harina.
      final draft = buildBatchDraftFromDetail(detail!).copyWith(
        expectedUnits: 100,
        multiplier: 5.0,
      );
      expect(draft.ingredientsCostCup, 5000);

      final flourBefore = (await catalog.getSupplyDetail(flour.id))!.supply;
      expect(flourBefore.stockQuantity, closeTo(10.0, 0.001));

      final batch = await batchRepo.recordCompletedBatch(
        draft,
        goodUnits: 100,
        defectiveUnits: 0,
      );
      expect(batch.status, BatchStatus.completed);
      expect(batch.availableAtHome, 100);
      expect(batch.goodUnits, 100);
      expect(batch.multiplier, closeTo(5.0, 0.001));
      expect(batch.totalCostCup, 5000);

      final flourAfter = (await catalog.getSupplyDetail(flour.id))!.supply;
      expect(flourAfter.stockQuantity, closeTo(0.0, 0.001));

      final sale = await commerce.recordQuickSale(
        QuickSaleDraft(
          productId: prod.id,
          totalUnits: 10,
          totalAmountCup: 1000,
          paymentMethod: PaymentMethod.cash,
          preferredFirstBatchId: batch.id,
        ),
      );
      expect(sale.unitsSold, 10);

      final after = await batchRepo.getBatchById(batch.id);
      expect(after!.availableAtHome, 90);
    },
  );
}
