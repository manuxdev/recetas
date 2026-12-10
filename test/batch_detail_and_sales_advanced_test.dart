import 'package:flutter_test/flutter_test.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/domain/model/commerce/models.dart';
import 'package:recetas/domain/model/dashboard/models.dart';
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
    'S27/S29 detalle de tanda, cambios/percances y sincronización con +5 min en horno',
    () async {
      final onboarding = getIt<OnboardingRepository>();
      final batchRepo = getIt<BatchRepository>();
      await onboarding.startWithSampleData();

      // 1) Tanda completada de ejemplo: verificar desglose y movimientos
      final all = await batchRepo.getAllBatches();
      final completed = all.firstWhere(
        (b) => b.status == BatchStatus.completed,
      );
      final detailBefore = await batchRepo.getBatchDetail(completed.id);
      expect(detailBefore, isNotNull);
      expect(detailBefore!.ingredients, isNotEmpty);
      expect(detailBefore.baseUnitCostCup, greaterThan(0));

      final origCost = detailBefore.batch.totalCostCup;
      final origGood = detailBefore.batch.goodUnits;

      // 2) Guardar cambios S29: +10 min de horno (+100 CUP) y 2 quemadas
      final updated = await batchRepo.saveBatchEvents(
        batchId: completed.id,
        events: const [
          BatchEventDraft(
            kind: BatchEventKind.extraOvenMin,
            deltaValue: 10,
            costDeltaCup: 100,
            unitsDelta: 0,
          ),
          BatchEventDraft(
            kind: BatchEventKind.burnedLost,
            deltaValue: 2,
            costDeltaCup: 0,
            unitsDelta: -2,
          ),
        ],
      );
      expect(updated, isNotNull);
      expect(updated!.events.length, 2);
      expect(updated.batch.totalCostCup, origCost + 100);
      expect(updated.batch.goodUnits, origGood - 2);
      expect(
        updated.realUnitCostCup,
        greaterThan(detailBefore.realUnitCostCup),
      );

      // 3) Iniciar una tanda en horno y agregar +5 min desde S24 crea evento extra_oven_min
      final catalog = getIt<CatalogRepository>();
      final versions = await catalog.getVersionsForProduct('prod_polvorones');
      final verDetail = await catalog.getVersionDetail(versions.first.id);
      final draft = buildBatchDraftFromDetail(verDetail!).copyWith(
        extraCosts: const [
          BatchExtraCost(id: 'gas', label: 'Gas', amountCup: 150),
        ],
      );
      final baking = await batchRepo.startBakingBatch(draft);
      final bakingCostBefore = baking.totalCostCup;
      await batchRepo.addMinutesToCurrentStage(baking.id, 5);

      final bakingDetail = await batchRepo.getBatchDetail(baking.id);
      expect(bakingDetail, isNotNull);
      expect(bakingDetail!.batch.totalCostCup, bakingCostBefore + 50);
      final ovenEvents = bakingDetail.events
          .where((e) => e.kind == BatchEventKind.extraOvenMin)
          .toList();
      expect(ovenEvents.length, 1);
      expect(ovenEvents.first.deltaValue, 5);
      expect(ovenEvents.first.costDeltaCup, 50);

      // 4) Pausar congela el tiempo, no deja cerrar la etapa y reanudar lo conserva
      final paused = await batchRepo.pauseCurrentStage(baking.id);
      expect(paused!.isPaused, isTrue);
      final frozen = paused.stageRemaining(DateTime.now())!;
      expect(
        paused.stageRemaining(DateTime.now().add(const Duration(minutes: 30))),
        frozen,
      );
      final stillBaking = await batchRepo.completeCurrentStage(baking.id);
      expect(stillBaking!.status, BatchStatus.baking);
      expect(stillBaking.currentStageIndex, paused.currentStageIndex);

      final pausedPlus = await batchRepo.addMinutesToCurrentStage(baking.id, 5);
      expect(pausedPlus!.isPaused, isTrue);
      expect(
        pausedPlus.stageRemaining(DateTime.now()),
        frozen + const Duration(minutes: 5),
      );

      final resumed = await batchRepo.resumeCurrentStage(baking.id);
      expect(resumed!.isPaused, isFalse);
      final left = resumed.stageRemaining(DateTime.now())!;
      expect(
        (frozen + const Duration(minutes: 5) - left).inSeconds.abs(),
        lessThanOrEqualTo(1),
      );

      // 5) Cancelar borra la tanda y repone el almacén a lo que había antes
      final suppliesBefore = {
        for (final s in await catalog.getAllSupplies()) s.id: s.stockQuantity,
      };
      final second = await batchRepo.startBakingBatch(draft);
      final afterStart = {
        for (final s in await catalog.getAllSupplies()) s.id: s.stockQuantity,
      };
      expect(
        afterStart.entries.any((e) => e.value < suppliesBefore[e.key]!),
        isTrue,
      );
      expect(await batchRepo.cancelBakingBatch(second.id), isTrue);
      expect(await batchRepo.getBatchById(second.id), isNull);
      for (final s in await catalog.getAllSupplies()) {
        expect(s.stockQuantity, closeTo(suppliesBefore[s.id]!, 1e-9));
      }
      expect(await batchRepo.cancelBakingBatch(second.id), isFalse);
    },
  );

  test(
    'S32 venta mixta descuenta stock FIFO en varios productos, agrupa en S30 y soporta Deshacer',
    () async {
      final onboarding = getIt<OnboardingRepository>();
      final catalog = getIt<CatalogRepository>();
      final commerce = getIt<CommerceRepository>();
      await onboarding.startWithSampleData();

      final stockBefore = await catalog.getProductsWithHomeStock();
      final polBefore = stockBefore
          .firstWhere((p) => p.product.id == 'prod_polvorones')
          .availableAtHome;
      final panBefore = stockBefore
          .firstWhere((p) => p.product.id == 'prod_panque')
          .availableAtHome;
      expect(polBefore, greaterThanOrEqualTo(3));
      expect(panBefore, greaterThanOrEqualTo(2));

      final recorded = await commerce.recordMixedSale(
        const MixedSaleDraft(
          lines: [
            MixedSaleLineDraft(
              productId: 'prod_polvorones',
              units: 3,
              amountCup: 270,
            ),
            MixedSaleLineDraft(
              productId: 'prod_panque',
              units: 2,
              amountCup: 360,
            ),
          ],
          paymentMethod: PaymentMethod.transfer,
        ),
      );

      expect(recorded.totalUnits, 5);
      expect(recorded.totalAmountCup, 630);
      expect(recorded.productCount, 2);

      // Stock descontado en ambos productos
      final stockAfter = await catalog.getProductsWithHomeStock();
      expect(
        stockAfter
            .firstWhere((p) => p.product.id == 'prod_polvorones')
            .availableAtHome,
        polBefore - 3,
      );
      expect(
        stockAfter
            .firstWhere((p) => p.product.id == 'prod_panque')
            .availableAtHome,
        panBefore - 2,
      );

      // En S30 aparece agrupada en una sola fila con el saleGroupId
      final overview = await commerce.getSalesOverview(SalesFeedPeriod.today);
      final mixedRow = overview.items.firstWhere(
        (i) => i.id == recorded.saleGroupId,
      );
      expect(mixedRow.amountCup, 630);
      expect(mixedRow.kind, SalesActivityKind.homeSale);

      // S33 abre el detalle mixto con 2 líneas
      final detail = await commerce.getSaleDetail(recorded.saleGroupId);
      expect(detail, isNotNull);
      expect(detail!.isMixed, isTrue);
      expect(detail.lines.length, 2);
      expect(detail.totalAmountCup, 630);

      // Deshacer restaura exactamente el stock original
      await commerce.undoMixedSale(recorded);
      final stockRestored = await catalog.getProductsWithHomeStock();
      expect(
        stockRestored
            .firstWhere((p) => p.product.id == 'prod_polvorones')
            .availableAtHome,
        polBefore,
      );
      expect(
        stockRestored
            .firstWhere((p) => p.product.id == 'prod_panque')
            .availableAtHome,
        panBefore,
      );
    },
  );

  test(
    'S33 editar venta simple reasigna FIFO preservando fecha y borrar + restaurar mantiene stock exacto',
    () async {
      final onboarding = getIt<OnboardingRepository>();
      final catalog = getIt<CatalogRepository>();
      final commerce = getIt<CommerceRepository>();
      await onboarding.startWithSampleData();

      final homeInitial = (await catalog.getProductsWithHomeStock())
          .firstWhere((p) => p.product.id == 'prod_polvorones')
          .availableAtHome;

      final recorded = await commerce.recordQuickSale(
        const QuickSaleDraft(
          productId: 'prod_polvorones',
          totalUnits: 6,
          totalAmountCup: 600,
          paymentMethod: PaymentMethod.cash,
        ),
      );
      final groupId = recorded.saleIds.first;
      final detailBefore = await commerce.getSaleDetail(groupId);
      expect(detailBefore, isNotNull);
      expect(detailBefore!.totalUnits, 6);
      final originalTimestamp = detailBefore.soldAt;

      // Editar bajando a 4 unidades a 110 CUP c/u (440 CUP) por transferencia
      final edited = await commerce.updateSingleProductSale(
        UpdateSaleDraft(
          saleGroupId: detailBefore.saleGroupId,
          productId: 'prod_polvorones',
          newUnits: 4,
          newTotalAmountCup: 440,
          paymentMethod: PaymentMethod.transfer,
        ),
      );
      expect(edited, isNotNull);
      expect(edited!.totalUnits, 4);
      expect(edited.totalAmountCup, 440);
      expect(edited.paymentMethod, PaymentMethod.transfer);
      expect(
        edited.soldAt.millisecondsSinceEpoch,
        originalTimestamp.millisecondsSinceEpoch,
      );

      final homeAfterEdit = (await catalog.getProductsWithHomeStock())
          .firstWhere((p) => p.product.id == 'prod_polvorones')
          .availableAtHome;
      expect(homeAfterEdit, homeInitial - 4);

      // Borrar venta devuelve las 4 unidades a sus tandas
      final backup = await commerce.deleteSaleGroup(edited.saleGroupId);
      expect(backup, isNotEmpty);
      expect(await commerce.getSaleDetail(edited.saleGroupId), isNull);

      final homeAfterDelete = (await catalog.getProductsWithHomeStock())
          .firstWhere((p) => p.product.id == 'prod_polvorones')
          .availableAtHome;
      expect(homeAfterDelete, homeInitial);

      // Deshacer borrado restaura las filas exactas
      await commerce.restoreSaleRows(backup);
      final restored = await commerce.getSaleDetail(edited.saleGroupId);
      expect(restored, isNotNull);
      expect(restored!.totalUnits, 4);
      expect(restored.totalAmountCup, 440);
    },
  );

  test(
    'S34 pérdida en casa y en un lugar descuenta stock sin doble conteo en Dashboard, S27 y S30',
    () async {
      final onboarding = getIt<OnboardingRepository>();
      final catalog = getIt<CatalogRepository>();
      final commerce = getIt<CommerceRepository>();
      final dashboard = getIt<DashboardRepository>();
      final batchRepo = getIt<BatchRepository>();
      await onboarding.startWithSampleData();

      // A) Pérdida en casa (2 Polvorones)
      final snapBeforeHome = await dashboard.loadSnapshot(DashboardPeriod.week);
      final polHomeBefore = (await catalog.getProductsWithHomeStock())
          .firstWhere((p) => p.product.id == 'prod_polvorones')
          .availableAtHome;

      final homeLoss = await commerce.recordLoss(
        const LossDraft(
          productId: 'prod_polvorones',
          units: 2,
          reason: LossReason.broken,
        ),
      );
      expect(homeLoss.unitsLost, 2);
      expect(homeLoss.lossCostCup, greaterThan(0));
      expect(homeLoss.settlementIds, isEmpty);

      final polHomeAfter = (await catalog.getProductsWithHomeStock())
          .firstWhere((p) => p.product.id == 'prod_polvorones')
          .availableAtHome;
      expect(polHomeAfter, polHomeBefore - 2);

      final snapAfterHome = await dashboard.loadSnapshot(DashboardPeriod.week);
      expect(
        snapAfterHome.realProfitCup,
        snapBeforeHome.realProfitCup - homeLoss.lossCostCup,
      );

      // Deshacer pérdida en casa restaura stock y ganancia real
      await commerce.undoLoss(homeLoss);
      final polRestored = (await catalog.getProductsWithHomeStock())
          .firstWhere((p) => p.product.id == 'prod_polvorones')
          .availableAtHome;
      expect(polRestored, polHomeBefore);
      final snapRestored = await dashboard.loadSnapshot(DashboardPeriod.week);
      expect(snapRestored.realProfitCup, snapBeforeHome.realProfitCup);

      // B) Pérdida en un lugar (2 Panqué en Bodega de Marta) — sin doble conteo
      final martaBefore = await commerce.getPlaceDetail('sp_marta');
      final unitsAtMartaBefore = martaBefore!.summary.unitsThere;
      final snapBeforePlace = await dashboard.loadSnapshot(
        DashboardPeriod.week,
      );
      final reportsBeforePlace = await dashboard.loadReports(ReportPeriod.week);

      final placeLoss = await commerce.recordLoss(
        const LossDraft(
          sellingPointId: 'sp_marta',
          productId: 'prod_panque',
          units: 2,
          reason: LossReason.stale,
        ),
      );
      expect(placeLoss.unitsLost, 2);
      expect(placeLoss.lossCostCup, greaterThan(0));
      expect(placeLoss.settlementIds, isNotEmpty);

      final martaAfter = await commerce.getPlaceDetail('sp_marta');
      expect(martaAfter!.summary.unitsThere, unitsAtMartaBefore - 2);

      // Dashboard y Reportes descuentan exactamente 1× lossCostCup
      final snapAfterPlace = await dashboard.loadSnapshot(DashboardPeriod.week);
      expect(
        snapAfterPlace.realProfitCup,
        snapBeforePlace.realProfitCup - placeLoss.lossCostCup,
      );
      final reportsAfterPlace = await dashboard.loadReports(ReportPeriod.week);
      expect(
        reportsAfterPlace.realProfitCup,
        reportsBeforePlace.realProfitCup - placeLoss.lossCostCup,
      );

      // En S30 aparece exactamente 1 fila de pérdida para este evento
      final salesToday = await commerce.getSalesOverview(SalesFeedPeriod.today);
      final lossFeedRows = salesToday.items
          .where((i) => i.kind == SalesActivityKind.loss)
          .toList();
      expect(lossFeedRows.length, 1);
      expect(lossFeedRows.first.amountCup, -placeLoss.lossCostCup);

      // En la tanda de Panqué, totalLostUnits suma exactamente 2 (no 4)
      final panBatches = (await batchRepo.getAllBatches())
          .where((b) => b.productId == 'prod_panque')
          .toList();
      final totalLostPan = panBatches.fold<int>(
        0,
        (s, b) => s + b.totalLostUnits,
      );
      expect(totalLostPan, 2);

      // Deshacer pérdida en lugar restaura las unidades en Marta y la ganancia real
      await commerce.undoLoss(placeLoss);
      final martaRestored = await commerce.getPlaceDetail('sp_marta');
      expect(martaRestored!.summary.unitsThere, unitsAtMartaBefore);
      final snapPlaceRestored = await dashboard.loadSnapshot(
        DashboardPeriod.week,
      );
      expect(snapPlaceRestored.realProfitCup, snapBeforePlace.realProfitCup);
    },
  );
}
