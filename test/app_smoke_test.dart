import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recetas/app/app.router.dart';
import 'package:recetas/app/app_view.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/domain/model/settings/models.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/onboarding/repositories.dart';
import 'package:recetas/domain/repository/settings/repositories.dart';
import 'package:recetas/l10n/gen/app_localizations.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:stacked_services/stacked_services.dart';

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

  Future<void> settleWithDb(WidgetTester tester, {Finder? waitFor}) async {
    // Alterna eventos reales del isolate FFI de SQLite con frames de UI antes
    // de esperar que terminen las animaciones (evita bloqueos dentro de FakeAsync).
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump(const Duration(milliseconds: 50));
      final targetReady = waitFor == null || waitFor.evaluate().isNotEmpty;
      if (i >= 4 &&
          targetReady &&
          find.byType(CircularProgressIndicator).evaluate().isEmpty &&
          find.byType(AppScreenSkeleton).evaluate().isEmpty) {
        break;
      }
    }
    await tester.pumpAndSettle();
  }

  /// Siembra el ejemplo antes de montar la app: arranca en el Shell (S10)
  /// sin pasar por S01, S04 ni el tour guiado.
  Future<void> seedSampleData(WidgetTester tester) async {
    await tester.runAsync(() async {
      await getIt<SettingsRepository>().setNotificationPermission(
        AppNotificationPermissionState.denied,
      );
      await getIt<OnboardingRepository>().startWithSampleData();
    });
  }

  /// Borrador de tanda del ejemplo con una sola etapa de horno de 5 min.
  Future<NewBatchDraft> buildSampleDraft() async {
    final catalogRepo = getIt<CatalogRepository>();
    final products = await catalogRepo.getProductsWithHomeStock();
    final targetProduct = products.first;
    final versions = await catalogRepo.getVersionsForProduct(
      targetProduct.product.id,
    );
    final detail = await catalogRepo.getVersionDetail(versions.first.id);

    final ing = detail!.ingredients.first;
    return NewBatchDraft(
      productId: targetProduct.product.id,
      versionId: detail.summary.id,
      productName: targetProduct.product.name,
      versionCode: detail.summary.code,
      versionTitle: detail.summary.title,
      batchNumber: detail.nextBatchNumber,
      baseYield: detail.summary.expectedYield,
      multiplier: 1.0,
      expectedUnits: detail.summary.expectedYield,
      ingredients: [
        DraftIngredientLine(
          supplyId: ing.supplyId,
          supplyName: ing.supplyName,
          baseQuantity: ing.quantity,
          unit: ing.unit,
          buyUnit: ing.buyUnit,
          conversionFactorToBuyUnit: ing.conversionFactorToBuyUnit,
          defaultPriceCup: ing.lastPriceCup,
          unitPriceCup: ing.lastPriceCup,
        ),
      ],
      stages: [detail.stages.first.copyWith(minutes: 5)],
      extraCosts: const [],
    );
  }

  testWidgets(
    'S26 Meter al horno abre el temporizador S24 y +5 muestra el aviso sobre el botón',
    (tester) async {
      await getIt<SettingsRepository>().setLanguageCode('es');
      await seedSampleData(tester);
      await tester.pumpWidget(const RecetasApp());
      await settleWithDb(tester, waitFor: find.text('¿Gané plata?'));

      final draft = await tester.runAsync(buildSampleDraft);
      unawaited(
        getIt<NavigationService>().navigateToBakeOvenView(draft: draft!),
      );
      final startCta = find.text('Meter al horno · 5 min');
      await settleWithDb(tester, waitFor: startCta);

      await tester.ensureVisible(startCta);
      await tester.pumpAndSettle();
      await tester.tap(startCta);
      await settleWithDb(tester, waitFor: find.text('Ya está'));

      // El temporizador corre: «¡Listo!» solo aparece al terminar.
      expect(find.text('Ya está'), findsOneWidget);
      expect(find.text('+5 min'), findsOneWidget);
      expect(find.text('¡Listo!'), findsNothing);

      await tester.tap(find.text('+5 min'));
      // Deja que SQLite (FFI) guarde los minutos antes de buscar el chip.
      for (
        var i = 0;
        i < 20 && find.text('+5 min').evaluate().length < 2;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      // Botón + chip flotante encima del botón.
      expect(find.text('+5 min'), findsNWidgets(2));
      expect(
        tester.getCenter(find.text('+5 min').last).dy,
        lessThan(tester.getCenter(find.text('+5 min').first).dy),
      );
      await settleWithDb(tester);
      expect(find.text('¡Listo!'), findsNothing);

      // Pausar congela el temporizador y Seguir lo reanuda.
      await tester.tap(find.text('Pausar'));
      // En pausa la cifra late sin fin: bombear frames en vez de asentar.
      for (var i = 0; i < 20 && find.text('Seguir').evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Seguir'), findsOneWidget);
      expect(find.text('En pausa'), findsOneWidget);
      await tester.tap(find.text('Seguir'));
      await settleWithDb(tester);
      expect(find.text('Pausar'), findsOneWidget);
      expect(find.text('En pausa'), findsNothing);

      // Minimizar baja S24 y deja ver el Shell que quedó debajo.
      await tester.tap(find.byTooltip('Minimizar'));
      await settleWithDb(tester, waitFor: find.text('¿Gané plata?'));
      expect(find.text('Ya está'), findsNothing);
      expect(find.text('¿Gané plata?'), findsOneWidget);
    },
  );

  testWidgets(
    'arranca en S01 Bienvenida, inicia limpio y cambia a Tandas vacío',
    (tester) async {
      await getIt<SettingsRepository>().setLanguageCode('es');
      await tester.pumpWidget(const RecetasApp());
      await tester.pumpAndSettle();

      expect(find.text('Empezar con mi primera receta'), findsOneWidget);

      await tester.tap(find.text('Empezar con mi primera receta'));
      await settleWithDb(tester, waitFor: find.text('Ahora no'));

      // Primer uso: S04 aparece antes de entrar al Shell.
      expect(find.text('Activar avisos'), findsOneWidget);
      await tester.tap(find.text('Ahora no'));
      await settleWithDb(
        tester,
        waitFor: find.text('Todavía no horneaste nada'),
      );

      expect(find.text('Todavía no horneaste nada'), findsOneWidget);
      expect(find.text('Ver componentes'), findsNothing);
      expect(find.text('Cargar datos de ejemplo'), findsNothing);

      // Tocar "Cargar tus recetas" abre el editor de producto real (sin stub).
      await tester.ensureVisible(find.text('Cargar tus recetas'));
      await tester.tap(find.text('Cargar tus recetas'));
      await settleWithDb(tester, waitFor: find.text('Producto nuevo'));
      expect(find.text('Producto nuevo'), findsOneWidget);

      await tester.tap(find.byTooltip('Cerrar'));
      await settleWithDb(tester);

      await tester.tap(find.text('Tandas').first);
      await settleWithDb(tester);

      expect(find.text('El horno está frío'), findsOneWidget);
    },
  );

  testWidgets(
    'arranca con datos de ejemplo en S10 y cambia el idioma global a inglés',
    (tester) async {
      await getIt<SettingsRepository>().setLanguageCode('es');
      await seedSampleData(tester);
      await tester.pumpWidget(const RecetasApp());
      await settleWithDb(tester);

      expect(find.text('¿Gané plata?'), findsOneWidget);
      expect(find.text('Ganancia real'), findsOneWidget);
      expect(find.text('Bolsillo'), findsOneWidget);
      expect(find.text('32 u'), findsOneWidget);

      await getIt<SettingsRepository>().setLanguageCode('en');
      await settleWithDb(tester);

      expect(find.text('Did I make money?'), findsOneWidget);
      expect(find.text('Real profit'), findsOneWidget);
      expect(find.text('In pocket'), findsOneWidget);
    },
  );

  testWidgets(
    'navega desde S10 a Vender (S31), Compré (S53) y pestañas Ventas/Insumos',
    (tester) async {
      await getIt<SettingsRepository>().setLanguageCode('es');
      await seedSampleData(tester);
      await tester.pumpWidget(const RecetasApp());
      await settleWithDb(tester);

      // Deslizar al final real de Inicio (por encima de la barra inferior fija)
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -800),
      );
      await tester.pumpAndSettle();

      // Abrir S31 Vender y guardar venta rápida
      final sellAction = find.text('Vender').last;
      await tester.ensureVisible(sellAction);
      await tester.pumpAndSettle();
      await tester.tap(sellAction);
      await settleWithDb(tester);

      expect(find.text('¿Cuántos?'), findsOneWidget);
      expect(find.text('Guardar venta'), findsOneWidget);

      await tester.tap(find.text('Guardar venta'));
      await settleWithDb(tester);
      expect(find.text('Deshacer'), findsOneWidget);

      await tester.tap(find.byTooltip('Cerrar'));
      await settleWithDb(tester);

      // Abrir S53 Compré desde Inicio
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -800),
      );
      await tester.pumpAndSettle();
      final boughtAction = find.text('Compré').last;
      await tester.ensureVisible(boughtAction);
      await tester.pumpAndSettle();
      await tester.tap(boughtAction);
      await settleWithDb(tester);

      expect(find.text('¿Qué compraste?'), findsOneWidget);
      expect(find.text('Guardar compra'), findsOneWidget);

      await tester.tap(find.byTooltip('Cerrar'));
      await settleWithDb(tester);

      // Cambiar a pestaña Ventas (S30)
      await tester.tap(find.text('Ventas').first);
      await settleWithDb(tester);
      expect(find.text('Me entró hoy'), findsOneWidget);

      // Cambiar a pestaña Insumos (S50)
      await tester.tap(find.text('Insumos').first);
      await settleWithDb(tester);
      expect(find.text('Nuevo insumo'), findsOneWidget);
    },
  );

  testWidgets(
    'navega desde S10 a Avisos (S11), Reportes (S12) y Ajustes/Tasa (S02-S03)',
    (tester) async {
      await getIt<SettingsRepository>().setLanguageCode('es');
      await seedSampleData(tester);
      await tester.pumpWidget(const RecetasApp());
      await settleWithDb(tester);

      // Abrir S11 Avisos y consejos desde la campana de S10
      await tester.tap(find.byTooltip('Avisos y consejos'));
      await settleWithDb(tester);
      expect(find.text('Avisos y consejos'), findsOneWidget);
      expect(find.text('PARA HACER HOY'), findsOneWidget);

      await tester.tap(find.byTooltip('Atrás'));
      await settleWithDb(tester);

      // Abrir S12 Reportes tocando "Ganancia real"
      await tester.tap(find.text('Ganancia real'));
      await settleWithDb(tester);
      expect(find.text('Reportes'), findsOneWidget);
      expect(find.text('¿Por qué no coinciden?'), findsOneWidget);

      await tester.tap(find.byTooltip('Atrás'));
      await settleWithDb(tester);

      // Abrir S02 Ajustes desde la tuerca de S10 y abrir S03 Tasa del dólar
      await tester.tap(find.byTooltip('Ajustes'));
      await settleWithDb(tester);
      expect(find.text('Ajustes'), findsOneWidget);
      expect(find.text('GASTOS FIJOS DEL HORNEADO'), findsOneWidget);

      await tester.tap(find.text('Tasa del dólar'));
      await settleWithDb(tester);
      expect(find.text('Tasa del dólar de hoy'), findsOneWidget);
      expect(find.text('Guardar tasa de hoy'), findsOneWidget);
    },
  );

  testWidgets(
    'navega por módulo Recetas S40 -> S41 Producto -> S44 Comparar y S45 Nuevo producto',
    (tester) async {
      await getIt<SettingsRepository>().setLanguageCode('es');
      await seedSampleData(tester);
      await tester.pumpWidget(const RecetasApp());
      await settleWithDb(tester);

      // Cambiar a pestaña Recetas (S40)
      await tester.tap(find.text('Recetas').first);
      await settleWithDb(tester);

      expect(find.text('Polvorones'), findsOneWidget);
      expect(find.text('Panqué'), findsOneWidget);
      expect(find.text('Precio'), findsOneWidget);

      // Abrir S41 Producto (Polvorones)
      await tester.tap(find.text('Polvorones'));
      await settleWithDb(tester);

      expect(find.text('Versiones'), findsOneWidget);
      expect(find.text('Hornear v3'), findsOneWidget);

      // Activar Comparar (S44)
      await tester.tap(find.text('Comparar'));
      await settleWithDb(tester);
      expect(find.text('Comparar 2'), findsOneWidget);

      await tester.tap(find.text('Comparar 2'));
      await settleWithDb(tester);
      expect(find.text('Comparar Polvorones'), findsOneWidget);

      // Volver a S40 y abrir S45 Producto nuevo
      await tester.tap(find.byTooltip('Atrás'));
      await settleWithDb(tester);
      await tester.tap(find.byTooltip('Atrás'));
      await settleWithDb(tester);

      await tester.tap(find.text('Producto'));
      await settleWithDb(tester);
      expect(find.text('Producto nuevo'), findsOneWidget);
      expect(find.text('Seguir con la receta'), findsOneWidget);
    },
  );

  testWidgets(
    'en iOS respeta SafeArea de iPhone y oculta alarma exacta exclusiva de Android en S02',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      tester.view.viewPadding = const FakeViewPadding(top: 59, bottom: 34);
      tester.view.padding = const FakeViewPadding(top: 59, bottom: 34);
      addTearDown(tester.view.reset);

      try {
        await getIt<SettingsRepository>().setLanguageCode('es');
        await seedSampleData(tester);
        await tester.pumpWidget(const RecetasApp());
        await settleWithDb(tester);

        expect(find.text('¿Gané plata?'), findsOneWidget);

        await tester.tap(find.byTooltip('Ajustes'));
        await settleWithDb(tester);

        expect(find.text('Avisos en pantalla'), findsOneWidget);
        expect(find.text('Alarma de horno al segundo'), findsNothing);

        await tester.tap(find.byTooltip('Atrás'));
        await settleWithDb(tester);
        expect(find.text('¿Gané plata?'), findsOneWidget);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );

  testWidgets(
    'navega S50 Insumos -> S51 Detalle de insumo -> S52 Editar insumo',
    (tester) async {
      await getIt<SettingsRepository>().setLanguageCode('es');
      await seedSampleData(tester);
      await tester.pumpWidget(const RecetasApp());
      await settleWithDb(tester);

      // Ir a pestaña Insumos (S50)
      await tester.tap(find.text('Insumos').first);
      await settleWithDb(tester);

      expect(find.text('Harina'), findsOneWidget);

      // Tocar Harina -> S51 Detalle de insumo
      await tester.tap(find.text('Harina'));
      await settleWithDb(tester);

      expect(find.text('HISTORIAL DE PRECIO'), findsOneWidget);
      expect(find.text('Compré Harina'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('EQUIVALENCIAS'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('EQUIVALENCIAS'), findsOneWidget);

      // Tocar botón Editar -> S52 Editar insumo
      await tester.tap(find.byTooltip('Editar insumo'));
      await settleWithDb(tester);

      expect(find.text('Editar insumo'), findsOneWidget);
      expect(find.text('¿Cuánto rinde en la receta?'), findsOneWidget);
      expect(find.text('Guardar insumo'), findsOneWidget);
    },
  );

  testWidgets(
    'navega S30 Ventas -> S60 Lugares -> S62 Detalle -> S65 Traer de vuelta y S61 Nuevo lugar',
    (tester) async {
      await getIt<SettingsRepository>().setLanguageCode('es');
      await seedSampleData(tester);
      await tester.pumpWidget(const RecetasApp());
      await settleWithDb(tester, waitFor: find.text('Ventas'));

      // Ir a pestaña Ventas (S30) y abrir Lugares (S60)
      await tester.tap(find.text('Ventas').first);
      await settleWithDb(tester);

      await tester.tap(find.text('Lugares · 3'));
      await settleWithDb(tester);

      expect(find.text('Lugares'), findsOneWidget);
      expect(find.text('Bodega de Marta'), findsOneWidget);
      expect(find.text('Cafetería La Esquina'), findsOneWidget);

      // Abrir detalle de Bodega de Marta (S62)
      await tester.tap(find.text('Bodega de Marta'));
      await settleWithDb(tester);

      expect(find.text('TIENE AHORA'), findsOneWidget);
      expect(
        find.text('Hay unidades que llevan varios días aquí'),
        findsOneWidget,
      );

      // Abrir S65 Traer de vuelta desde el botón Traer
      await tester.tap(find.text('Traer'));
      await settleWithDb(tester);

      expect(find.text('Traer de vuelta'), findsOneWidget);
      expect(find.text('Vuelven a casa'), findsWidgets);

      // Volver a S60 y abrir S61 Nuevo lugar
      await tester.tap(find.byTooltip('Cerrar'));
      await settleWithDb(tester);
      await tester.tap(find.byTooltip('Atrás'));
      await settleWithDb(tester);

      await tester.drag(find.byType(ListView).first, const Offset(0, -400));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nuevo lugar'));
      await settleWithDb(tester);

      expect(find.text('Nuevo lugar'), findsOneWidget);
      expect(find.text('¿Cuándo te paga?'), findsOneWidget);
      expect(find.text('Guardar lugar'), findsOneWidget);
    },
  );

  testWidgets(
    'navega S20 Tandas -> S27 Detalle de tanda -> S29 Cambios y percances',
    (tester) async {
      await getIt<SettingsRepository>().setLanguageCode('es');
      await seedSampleData(tester);
      await tester.pumpWidget(const RecetasApp());
      await settleWithDb(tester, waitFor: find.text('Tandas'));

      // Ir a pestaña Tandas (S20) y deslizar hasta tandas terminadas
      await tester.tap(find.text('Tandas').first);
      await settleWithDb(tester, waitFor: find.text('Terminadas'));

      final batchListScroll = find.descendant(
        of: find.byType(ListView).first,
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Polvorones · v3 · T12'),
        220,
        scrollable: batchListScroll,
      );
      await tester.pumpAndSettle();

      // Abrir detalle de la tanda terminada (S27)
      await tester.tap(find.text('Polvorones · v3 · T12'));
      await settleWithDb(tester, waitFor: find.text('Ganancia hasta ahora'));

      expect(find.text('Ganancia hasta ahora'), findsOneWidget);
      expect(find.text('Movimientos'), findsOneWidget);

      // Abrir S29 Cambios y percances desde el enlace de costo
      await tester.tap(find.textContaining('Costó ').first);
      await settleWithDb(tester, waitFor: find.text('¿Pasó algo?'));

      expect(find.text('¿Pasó algo?'), findsOneWidget);
      expect(find.text('Usé más o menos de algo'), findsOneWidget);
      expect(find.text('Más tiempo de horno'), findsOneWidget);
    },
  );

  testWidgets(
    'navega S30 Ventas -> S32 Venta mixta, S33 Detalle de venta y S34 Pérdida',
    (tester) async {
      await getIt<SettingsRepository>().setLanguageCode('es');
      await seedSampleData(tester);
      await tester.pumpWidget(const RecetasApp());
      await settleWithDb(tester, waitFor: find.text('Ventas'));

      // Ir a pestaña Ventas (S30)
      await tester.tap(find.text('Ventas').first);
      await settleWithDb(tester, waitFor: find.text('Me entró hoy'));

      // 1) Abrir S32 Venta mixta
      await tester.tap(find.text('Venta mixta'));
      await settleWithDb(tester, waitFor: find.text('¿Qué se llevó?'));
      expect(find.text('Varias cosas, un solo pago'), findsOneWidget);
      expect(find.text('¿Cuánto te dio en total?'), findsOneWidget);

      await tester.tap(find.byTooltip('Cerrar'));
      await settleWithDb(tester, waitFor: find.text('Me entró hoy'));

      // 2) Abrir S34 Pérdida
      await tester.tap(find.text('Pérdida'));
      await settleWithDb(
        tester,
        waitFor: find.text('Lo que no se pudo vender'),
      );
      expect(find.text('¿Dónde estaban?'), findsOneWidget);
      expect(find.text('Anotar pérdida'), findsOneWidget);

      await tester.tap(find.byTooltip('Cerrar'));
      await settleWithDb(tester, waitFor: find.text('Me entró hoy'));

      // 3) Abrir S33 Detalle de venta tocando una venta en casa del feed
      final salesListScroll = find.descendant(
        of: find.byType(ListView).first,
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.textContaining('polvorones'),
        200,
        scrollable: salesListScroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('polvorones').first);
      await settleWithDb(tester, waitFor: find.text('Te entró'));

      expect(find.text('Te entró'), findsOneWidget);
      expect(find.text('Editar'), findsOneWidget);
      expect(find.text('Borrar'), findsOneWidget);
    },
  );

  testWidgets(
    'BakeSelectView no produce RenderFlex overflow en pantalla 393x852',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(393, 852));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await getIt<SettingsRepository>().setLanguageCode('es');

      await seedSampleData(tester);
      await tester.pumpWidget(const RecetasApp());
      await settleWithDb(tester, waitFor: find.text('Hornear'));

      final bakeBtn = find.text('Hornear').last;
      await tester.ensureVisible(bakeBtn);
      await tester.pumpAndSettle();
      await tester.tap(bakeBtn);
      await settleWithDb(tester, waitFor: find.text('Polvorones'));

      expect(find.text('Polvorones'), findsOneWidget);
      expect(find.text('Panqué'), findsOneWidget);
      expect(find.text('Pan'), findsOneWidget);
    },
  );

  testWidgets(
    'BakeSelectView no produce RenderFlex overflow en pantalla angosta 360x800',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await getIt<SettingsRepository>().setLanguageCode('es');

      await seedSampleData(tester);
      await tester.pumpWidget(const RecetasApp());
      await settleWithDb(tester, waitFor: find.text('Hornear'));

      final bakeBtn = find.text('Hornear').last;
      await tester.ensureVisible(bakeBtn);
      await tester.pumpAndSettle();
      await tester.tap(bakeBtn);
      await settleWithDb(tester, waitFor: find.text('Polvorones'));

      expect(find.text('Polvorones'), findsOneWidget);
      expect(find.text('Panqué'), findsOneWidget);
      expect(find.text('Pan'), findsOneWidget);
    },
  );

  testWidgets(
    'navega S50 Precios -> Almacén -> S54 Para comprar y S51 Detalle -> S55 Contar lo que hay',
    (tester) async {
      await getIt<SettingsRepository>().setLanguageCode('es');
      await seedSampleData(tester);
      await tester.pumpWidget(const RecetasApp());
      await settleWithDb(tester, waitFor: find.text('Insumos'));

      // 1) Abrir pestaña Insumos (S50 arranca en Precios a la izquierda)
      await tester.tap(find.text('Insumos').first);
      await settleWithDb(tester, waitFor: find.text('Harina'));

      expect(find.text('Precios'), findsOneWidget);
      expect(find.text('Almacén'), findsOneWidget);
      // Precios está a la izquierda y Almacén a la derecha, mostrando primero Precios.
      expect(
        tester.getTopLeft(find.text('Precios')).dx,
        lessThan(tester.getTopLeft(find.text('Almacén')).dx),
      );
      expect(find.text('Subió'), findsOneWidget);

      // 2) Cambiar al tab Almacén a la derecha y verificar banner rosa fiel al diseño
      await tester.tap(find.text('Almacén'));
      await tester.pumpAndSettle();
      expect(find.text('Ver lista para comprar'), findsOneWidget);

      // Abrir S54 Para comprar desde el botón del banner rosa (inicia sin marcar)
      await tester.tap(find.text('Ver lista para comprar'));
      await settleWithDb(tester, waitFor: find.text('Para comprar'));

      expect(find.textContaining('Manteca'), findsOneWidget);
      expect(find.textContaining('Huevos'), findsOneWidget);
      expect(find.text('2 cosas'), findsOneWidget);
      expect(find.text('Marca lo que compraste'), findsOneWidget);

      await tester.tap(find.textContaining('Manteca'));
      await tester.tap(find.textContaining('Huevos'));
      await tester.pumpAndSettle();
      expect(find.text('2 de 2 marcados'), findsOneWidget);
      expect(find.text('Anotar 2 compras'), findsOneWidget);

      // Volver a S50 (conserva vista Almacén)
      await tester.tap(find.byTooltip('Atrás'));
      await settleWithDb(tester, waitFor: find.text('Harina'));

      // 3) Abrir S51 Detalle de Harina y verificar card amarilla + sección Entró y salió -> S55
      await tester.tap(find.text('Harina'));
      await settleWithDb(tester, waitFor: find.text('En el almacén'));

      expect(find.text('En el almacén'), findsOneWidget);
      expect(find.text('Avísame con menos de'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Entró y salió'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Entró y salió'), findsOneWidget);
      await tester.tap(find.text('Contar lo que hay'));
      await settleWithDb(tester, waitFor: find.text('Guardar conteo'));

      expect(find.text('Contaste ahora'), findsOneWidget);
      expect(find.text('Guardar conteo'), findsOneWidget);
    },
  );

  testWidgets(
    'SuppliesView (Precios y Almacén) no produce overflow en pantalla angosta 360x800',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await getIt<SettingsRepository>().setLanguageCode('es');

      await seedSampleData(tester);
      await tester.pumpWidget(const RecetasApp());
      await settleWithDb(tester, waitFor: find.text('Insumos'));

      await tester.tap(find.text('Insumos').first);
      await settleWithDb(tester, waitFor: find.text('Harina'));
      expect(find.text('Subió'), findsOneWidget);

      await tester.tap(find.text('Almacén'));
      await tester.pumpAndSettle();
      expect(find.text('Ver lista para comprar'), findsOneWidget);

      await tester.tap(find.text('Ver lista para comprar'));
      await settleWithDb(tester, waitFor: find.text('Para comprar'));
      expect(find.text('2 cosas'), findsOneWidget);
    },
  );

  testWidgets(
    'AppLoadErrorCard muestra etiqueta Reintentar en lugar de Deshacer',
    (tester) async {
      var retried = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AppLoadErrorCard(
              title: 'No se pudo abrir',
              message: 'Inténtalo otra vez.',
              onRetry: () => retried = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Reintentar'), findsOneWidget);
      expect(find.text('Deshacer'), findsNothing);
      await tester.tap(find.text('Reintentar'));
      expect(retried, isTrue);
    },
  );

  testWidgets(
    'AppCroissantRefresh invoca onRefresh al arrastrar hacia abajo en el tope',
    (tester) async {
      var refreshes = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AppCroissantRefresh(
              onRefresh: () async {
                refreshes++;
              },
              child: ListView(
                children: const [
                  SizedBox(height: 120, child: Center(child: Text('Tope'))),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView), const Offset(0, 220));
      await tester.pumpAndSettle();
      expect(refreshes, 1);
    },
  );

  testWidgets(
    'Completar etapa de horno suma aviso en Inicio y actualiza badge de Tandas',
    (tester) async {
      await getIt<SettingsRepository>().setLanguageCode('es');
      await seedSampleData(tester);
      await tester.pumpWidget(const RecetasApp());
      await settleWithDb(tester, waitFor: find.text('¿Gané plata?'));

      final started = await tester.runAsync(() async {
        final batchRepo = getIt<BatchRepository>();
        final draft = await buildSampleDraft();
        final batch = await batchRepo.startBakingBatch(draft);
        await batchRepo.completeCurrentStage(batch.id, force: true);
        return batch;
      });
      await settleWithDb(tester);

      await tester.tap(find.byTooltip('Avisos y consejos'));
      await settleWithDb(tester, waitFor: find.text('Avisos y consejos'));
      expect(
        find.textContaining(
          'Tanda ${started!.batchNumber}',
          findRichText: true,
        ),
        findsWidgets,
      );
      expect(
        find.textContaining(
          'falta contar cuántas salieron',
          findRichText: true,
        ),
        findsWidgets,
      );
    },
  );
}
