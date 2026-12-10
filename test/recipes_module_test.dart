import 'package:flutter_test/flutter_test.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/onboarding/repositories.dart';
import 'package:recetas/ui/widgets/widgets.dart';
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

  test('QuantityFormat.decimal, DecimalKeypadController y UnitConverter', () {
    expect(QuantityFormat.decimal(6.0), '6');
    expect(QuantityFormat.decimal(1.25), '1,25');
    expect(QuantityFormat.decimal(0.5, locale: 'en'), '0.5');

    final ctrl = DecimalKeypadController(initialValue: 1.5);
    expect(ctrl.doubleValue, 1.5);
    ctrl.pressKey('del');
    ctrl.pressKey('2');
    ctrl.pressKey('5');
    expect(ctrl.doubleValue, 1.25);

    // 3,5 tazas de harina = 1 lb = 550 CUP
    expect(
      UnitConverter.lineCostCup(
        quantity: 3.5,
        recipeUnit: 'taza',
        buyUnit: 'lb',
        buyUnitPriceCup: 550,
      ),
      550,
    );
  });

  test(
    'CatalogRepository lista libro de recetas y crea/clona S26 correctamente',
    () async {
      await getIt<OnboardingRepository>().startWithSampleData();
      final catalog = getIt<CatalogRepository>();

      final book = await catalog.getRecipeBook();
      expect(book.length, 3);
      final panque = book.firstWhere((e) => e.product.id == 'prod_panque');
      expect(panque.isLowMargin, isTrue);

      // Editar versión con tandas (ver_pol_v3) debe clonar a v4 sin alterar v3 (S26).
      final polVersionsBefore = await catalog.getVersionsForProduct(
        'prod_polvorones',
      );
      final v3Detail = await catalog.getVersionDetail('ver_pol_v3');
      expect(v3Detail, isNotNull);

      final cloned = await catalog.saveRecipeVersion(
        RecipeVersionDraft(
          baseVersionId: 'ver_pol_v3',
          productId: 'prod_polvorones',
          title: 'Con azúcar extra',
          expectedYield: v3Detail!.summary.expectedYield,
          ingredients: [
            for (final ing in v3Detail.ingredients)
              DraftVersionIngredient(
                supplyId: ing.supplyId,
                quantity: ing.quantity,
                unit: ing.unit,
              ),
          ],
          stages: v3Detail.stages,
        ),
      );
      expect(cloned.code, 'v4');
      final polVersionsAfter = await catalog.getVersionsForProduct(
        'prod_polvorones',
      );
      expect(polVersionsAfter.length, polVersionsBefore.length + 1);

      // Editar v4 (0 tandas) debe actualizarla en sitio sin crear v5.
      final updatedV4 = await catalog.saveRecipeVersion(
        RecipeVersionDraft(
          baseVersionId: cloned.id,
          productId: 'prod_polvorones',
          title: 'Con más azúcar y vainilla',
          expectedYield: 105,
          ingredients: [
            for (final ing in v3Detail.ingredients)
              DraftVersionIngredient(
                supplyId: ing.supplyId,
                quantity: ing.quantity,
                unit: ing.unit,
              ),
          ],
          stages: v3Detail.stages,
        ),
      );
      expect(updatedV4.id, cloned.id);
      expect(updatedV4.expectedYield, 105);

      // Flujo completo S45 -> S43 -> S46: crear producto nuevo y receta v1.
      final prod = await catalog.saveProduct(
        const ProductDraft(
          name: 'Galletas de coco',
          photoKey: 'galletas_de_coco',
          unitName: 'unidad',
          shelfLifeDays: 5,
          defaultPriceCup: 40,
        ),
      );
      final supplies = await catalog.getAllSupplies();
      final v1 = await catalog.saveRecipeVersion(
        RecipeVersionDraft(
          productId: prod.id,
          title: 'Receta base',
          expectedYield: 60,
          ingredients: [
            DraftVersionIngredient(
              supplyId: supplies.first.id,
              quantity: 2.0,
              unit: supplies.first.buyUnit,
            ),
          ],
          stages: const [
            RecipeStage(
              index: 1,
              name: 'Hornear',
              temperatureNote: '180°',
              minutes: 20,
            ),
          ],
        ),
      );
      final stats = await catalog.getVersionFullStats(v1.id);
      expect(stats, isNotNull);
      expect(stats!.todayUnitCostCup, greaterThan(0));
    },
  );
}
