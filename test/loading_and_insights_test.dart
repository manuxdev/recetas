import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/dashboard/models.dart';
import 'package:recetas/domain/model/settings/models.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/dashboard/repositories.dart';
import 'package:recetas/domain/repository/onboarding/repositories.dart';
import 'package:recetas/domain/repository/settings/repositories.dart';
import 'package:recetas/l10n/gen/app_localizations.dart';
import 'package:recetas/ui/theme/theme.dart';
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

  testWidgets('AppDelayedLoader aplica regla < 300 ms nada y L7 con reintento', (
    tester,
  ) async {
    var retried = false;

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: AppDelayedLoader(
              isLoading: true,
              hasData: false,
              skeleton: Text('SKELETON_ACTIVO'),
              child: Text('CONTENIDO_FINAL'),
            ),
          ),
        ),
      ),
    );

    // A los 100 ms (< 300 ms) no debe verse ni el skeleton ni el contenido.
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('SKELETON_ACTIVO'), findsNothing);
    expect(find.text('CONTENIDO_FINAL'), findsNothing);

    // Superados los 300 ms ya aparece el skeleton.
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('SKELETON_ACTIVO'), findsOneWidget);

    // Con error sin datos muestra AppLoadErrorCard (L7) con acción de reintento.
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AppDelayedLoader(
            isLoading: false,
            hasData: false,
            skeleton: const Text('SKELETON_ACTIVO'),
            errorTitle: 'No pudimos cargar',
            errorBody: 'Tus datos están a salvo.',
            onRetry: () => retried = true,
            child: const Text('CONTENIDO_FINAL'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('No pudimos cargar', findRichText: true),
      findsOneWidget,
    );
    await tester.tap(find.text('Reintentar'));
    await tester.pump();
    expect(retried, isTrue);
  });

  test(
    'SettingsRepository persiste extras fijos y permiso de avisos',
    () async {
      final repo = getIt<SettingsRepository>();

      expect(repo.current.defaultExtraIds, equals(['gas', 'bags']));
      expect(
        repo.current.notificationPermission,
        AppNotificationPermissionState.unasked,
      );

      await repo.toggleDefaultExtra('power');
      expect(
        repo.current.defaultExtraIds,
        containsAll(['gas', 'bags', 'power']),
      );

      await repo.toggleDefaultExtra('gas');
      expect(repo.current.defaultExtraIds, isNot(contains('gas')));

      await repo.setNotificationPermission(
        AppNotificationPermissionState.granted,
      );
      expect(
        repo.current.notificationPermission,
        AppNotificationPermissionState.granted,
      );
    },
  );

  test(
    'CatalogRepository guarda tasa USD, opciones de precio y precio default',
    () async {
      await getIt<OnboardingRepository>().startWithSampleData();
      final catalog = getIt<CatalogRepository>();

      final historyBefore = await catalog.getExchangeRateHistory(limit: 6);
      expect(historyBefore, isNotEmpty);

      await catalog.saveExchangeRate(1025);
      final latest = await catalog.getLatestUsdRate();
      expect(latest?.rateCupPerUsd, 1025);

      final options = await catalog.getAllVersionPricingOptions();
      expect(options, isNotEmpty);
      final first = options.first;
      expect(first.todayUnitCostCup, greaterThan(0));

      await catalog.updateProductDefaultPrice(
        productId: first.productId,
        priceCup: 195,
      );
      final updated = await catalog.getAllVersionPricingOptions();
      final reloaded = updated.firstWhere(
        (o) => o.versionId == first.versionId,
      );
      expect(reloaded.currentPriceCup, 195);
    },
  );

  test(
    'DashboardRepository carga S12 Reportes y avisos agrupados S11',
    () async {
      await getIt<OnboardingRepository>().startWithSampleData();
      final dashboard = getIt<DashboardRepository>();

      final snapshot = await dashboard.loadSnapshot(DashboardPeriod.week);
      expect(snapshot.alerts, isNotEmpty);
      expect(
        snapshot.alerts.any((a) => a.group == DashboardAlertGroup.today),
        isTrue,
      );

      final reports = await dashboard.loadReports(ReportPeriod.week);
      expect(reports.byProduct, isNotEmpty);
      expect(reports.byBatch, isNotEmpty);
      expect(reports.byPlace, isNotEmpty);
    },
  );
}
