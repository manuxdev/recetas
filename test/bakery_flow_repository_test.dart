import 'package:flutter_test/flutter_test.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/domain/model/dashboard/models.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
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
}
