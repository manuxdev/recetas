import 'package:flutter_test/flutter_test.dart';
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
    'S31 venta rápida FIFO actualiza stock, Ganancia real, Bolsillo y se revierte con Deshacer',
    () async {
      final onboarding = getIt<OnboardingRepository>();
      final catalog = getIt<CatalogRepository>();
      final commerce = getIt<CommerceRepository>();
      final dashboard = getIt<DashboardRepository>();

      await onboarding.startWithSampleData();

      final beforeSnap = await dashboard.loadSnapshot(DashboardPeriod.week);
      final beforeProds = await catalog.getProductsWithHomeStock();
      final polBefore = beforeProds
          .firstWhere((p) => p.product.id == 'prod_polvorones')
          .availableAtHome;
      expect(polBefore, greaterThanOrEqualTo(10));

      final sale = await commerce.recordQuickSale(
        const QuickSaleDraft(
          productId: 'prod_polvorones',
          totalUnits: 5,
          totalAmountCup: 550,
          paymentMethod: PaymentMethod.cash,
        ),
      );
      expect(sale.unitsSold, 5);
      expect(sale.totalAmountCup, 550);

      final afterSnap = await dashboard.loadSnapshot(DashboardPeriod.week);
      final afterProds = await catalog.getProductsWithHomeStock();
      final polAfter = afterProds
          .firstWhere((p) => p.product.id == 'prod_polvorones')
          .availableAtHome;

      expect(polAfter, polBefore - 5);
      expect(afterSnap.pocketCup, beforeSnap.pocketCup + 550);
      expect(
        afterSnap.realProfitCup,
        beforeSnap.realProfitCup + sale.profitCup,
      );

      // Deshacer restaura métricas y stock exactamente como estaban antes.
      await commerce.undoQuickSale(sale);
      final revertedSnap = await dashboard.loadSnapshot(DashboardPeriod.week);
      final revertedProds = await catalog.getProductsWithHomeStock();
      final polReverted = revertedProds
          .firstWhere((p) => p.product.id == 'prod_polvorones')
          .availableAtHome;

      expect(polReverted, polBefore);
      expect(revertedSnap.pocketCup, beforeSnap.pocketCup);
      expect(revertedSnap.realProfitCup, beforeSnap.realProfitCup);
    },
  );

  test(
    'S63 entrega a un lugar y S64 cuadre cobran deuda anterior y actualizan En la calle y Por cobrar',
    () async {
      final onboarding = getIt<OnboardingRepository>();
      final commerce = getIt<CommerceRepository>();
      final dashboard = getIt<DashboardRepository>();

      await onboarding.startWithSampleData();

      // Entregar 10 polvorones a Vecina Ana (32 -> 42 en la calle).
      final delivered = await commerce.recordDelivery(
        sellingPointId: 'sp_ana',
        lines: const [
          DeliveryLineDraft(
            productId: 'prod_polvorones',
            units: 10,
            unitPriceCup: 100,
          ),
        ],
      );
      expect(delivered.previousUnitsOnStreet, 32);
      expect(delivered.newUnitsOnStreet, 42);

      // En Cafetería La Esquina hay 20 polvorones a 110 y 1.800 CUP por cobrar previos.
      final ctx = await commerce.getSettlementContext('sp_esquina');
      expect(ctx, isNotNull);
      expect(ctx!.priorOwedCup, 1800);
      expect(ctx.products.single.unitsThere, 20);

      // Cuadrar 15 vendidas (1.650) + 1 perdida + saldar todo (1.650 + 1.800 = 3.450).
      final closed = await commerce.closeSettlement(
        const CloseSettlementDraft(
          sellingPointId: 'sp_esquina',
          lines: [
            ProductSettlementInput(
              productId: 'prod_polvorones',
              unitsSold: 15,
              unitsLost: 1,
            ),
          ],
          receivedAmountCup: 3450,
        ),
      );
      expect(closed.unitsRemainingThere, 4);
      expect(closed.remainingOwedCup, 0);

      final dashAfter = await dashboard.loadSnapshot(DashboardPeriod.week);
      expect(dashAfter.amountOwedCup, 0);
      expect(
        dashAfter.alerts.any((a) => a.key == 'collection_sp_esquina'),
        isFalse,
      );
    },
  );

  test(
    'S53 compra de insumo actualiza precio, calcula impacto en receta y revierte con Deshacer',
    () async {
      final onboarding = getIt<OnboardingRepository>();
      final catalog = getIt<CatalogRepository>();
      final dashboard = getIt<DashboardRepository>();

      await onboarding.startWithSampleData();

      final beforeSnap = await dashboard.loadSnapshot(DashboardPeriod.week);
      final suppliesBefore = await catalog.getAllSupplies();
      final flourBefore = suppliesBefore.firstWhere((s) => s.id == 'sup_flour');
      expect(flourBefore.lastPriceCup, 550);

      final impact = await catalog.getRecipeImpactForSupply(
        supplyId: 'sup_flour',
        newUnitPriceCup: 650,
      );
      expect(impact, isNotNull);
      expect(
        impact!.projectedUnitCostCup,
        greaterThan(impact.currentUnitCostCup),
      );

      final recorded = await catalog.recordSupplyPurchase(
        const SupplyPurchaseDraft(
          supplyId: 'sup_flour',
          quantity: 2,
          unit: 'lb',
          totalPaidCup: 1300,
        ),
      );
      expect(recorded.updatedSupply.lastPriceCup, 650);
      expect(recorded.updatedSupply.previousPriceCup, 550);

      final afterSnap = await dashboard.loadSnapshot(DashboardPeriod.week);
      expect(afterSnap.pocketCup, beforeSnap.pocketCup - 1300);

      await catalog.undoSupplyPurchase(recorded);
      final suppliesAfterUndo = await catalog.getAllSupplies();
      final flourAfterUndo = suppliesAfterUndo.firstWhere(
        (s) => s.id == 'sup_flour',
      );
      expect(flourAfterUndo.lastPriceCup, 550);

      final snapAfterUndo = await dashboard.loadSnapshot(DashboardPeriod.week);
      expect(snapAfterUndo.pocketCup, beforeSnap.pocketCup);
    },
  );
}
