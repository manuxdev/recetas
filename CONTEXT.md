# CONTEXT.md — Contexto del proyecto Recetas

> Documentación viva de la arquitectura actual y estado de implementación.
> Reglas obligatorias detalladas: **`RULES.md`**.

---

## Propósito del producto
Aplicación móvil Android e iOS (Flutter) para un panadero artesanal que vende unidades sueltas (polvorones, panqué, pan) en casa y en puntos de venta. Permite conocer costo por tanda, costo unitario, calidad, ganancia real vs. dinero en bolsillo, cobros pendientes y frescura en puntos de venta. Todo el detalle funcional está en `PRODUCT.md` y el mapa de pantallas en `handoff/Pantallas.md` (`S01–S65`, `N1–N3`).

---

## Stack y arquitectura
- **Framework:** Flutter `3.38.10` / Dart `3.10.9` (fijado en `.fvmrc`).
- **Arquitectura:** Clean Architecture + MVVM modularizada por capas (`domain`, `data`, `di`, `ui`).
- **State management:** Stacked (`BaseViewModel`, `IndexTrackingViewModel`, `StackedView`, `StackedRouter`).
- **DI:** GetIt (`lib/di/`, instancia global `getIt`) con registros separados por capa (`appLocator`, `dataLocator`, `domainLocator`, `viewLocator`).
- **Persistencia local:** `sqflite` (`LocalDatabaseDt` / `LocalDatabaseImplDt`, base `recetas.db` versión 5 con 22 tablas) + `shared_preferences` (`LocalPreferencesDt`).
- **UI reactiva local:** `flutter_hooks` (`HookWidget`) para widgets puramente visuales.
- **Localización:** `flutter_localizations` + `gen-l10n` (`es` plantilla + `en`).
- **Dirección visual:** `1b Papel de panadería` + barra inferior `2c Etiqueta colgante` (`handoff/CLAUDE.md`).

### Flujo obligatorio de capas
```text
View → ViewModel → Repository → DataSource → (LocalDatabaseDt | LocalPreferencesDt | futuro API REST / Sync)
```

---

## Esquema SQLite (`recetas.db`, versión 5)
Tablas creadas en `LocalDatabaseImplDt._onCreate` / `_onUpgrade`:
- **Configuración de catálogo, insumos y almacén:** `exchange_rates`, `supplies` (con `stock_quantity` y `min_stock`), `supply_purchases`, `supply_conversions`, `supply_movements`, `products`, `recipe_versions`, `recipe_ingredients`, `recipe_stages`.
- **Producción y calidad:** `batches`, `batch_ingredients`, `batch_extra_costs`, `batch_stages`, `batch_events`, `quality_checks` (con `photo_path` y `voice_note_path`).
- **Ventas, lugares y avisos:** `selling_points`, `selling_point_prices`, `deliveries`, `settlements`, `sales` (con `sale_group_id`), `losses`, `dismissed_alerts`.

---

## DI actual (`lib/di/`)

- **`app.locator.dart`:** `NavigationService`, `BottomSheetService`, `SnackbarService` (`registerLazySingleton`).
- **`data.locator.dart`:**
  - `LocalPreferencesDt` → `LocalPreferencesImplDt(SharedPreferences)` (`registerSingleton`).
  - `LocalDatabaseDt` → `LocalDatabaseImplDt` (`registerSingleton`, inicializado en bootstrap con `init()`).
  - `SettingsDt` / `SettingsRepository` (`registerLazySingleton`, inicializado en bootstrap).
  - `OnboardingDt` / `OnboardingRepository` (`registerLazySingleton`, inicializado en bootstrap).
  - `CatalogDt` / `CatalogRepository` (`registerLazySingleton`).
  - `BatchDt` / `BatchRepository` (`registerLazySingleton`).
  - `CommerceDt` / `CommerceRepository` (`registerLazySingleton`).
  - `DashboardDt` / `DashboardRepository` (`registerLazySingleton`).
  - `NotificationsDt` / `NotificationsRepository` (`registerLazySingleton`, inicializado en bootstrap; `flutter_local_notifications` + `timezone` con degradación segura en tests).
  - `MediaDt` / `MediaRepository` (`registerLazySingleton`; `image_picker`, `record`, `audioplayers` y `path_provider` con degradación segura en tests).
- **`domain.locator.dart`:** reservado para contextos y casos de uso compartidos de dominio; cálculos de conversión de insumos, costo por tanda y precios redondeados centralizados en `lib/domain/model/catalog/cost_calculator.dart` (`SupplyCostMath`, `BatchCostMath`, `PriceMath`).
- **`view.locator.dart`:** `GuideShellBridge` + `GuideCoordinator` (`registerLazySingleton`, Showcase scope `recetas`); resto de ViewModels como `registerFactory` (`AppViewModel`, `WelcomeViewModel`, `GuideHubViewModel`, `ShellViewModel`, `HomeViewModel`, …).

---

## Rutas actuales (`lib/app/app.dart`)

```dart
@StackedApp(
  routes: [
    MaterialRoute(page: WelcomeView, initial: true),
    MaterialRoute(page: ShellView),
    MaterialRoute(page: BakeSelectView),
    MaterialRoute(page: BakeIngredientsView),
    MaterialRoute(page: BakeOvenView),
    MaterialRoute(page: OvenTimerView),
    MaterialRoute(page: QualityCheckView),
    MaterialRoute(page: QuickSaleView),
    MaterialRoute(page: DeliverView),
    MaterialRoute(page: SettlementView),
    MaterialRoute(page: QuickPurchaseView),
    MaterialRoute(page: SettingsView),
    MaterialRoute(page: GuideHubView),
    MaterialRoute(page: NotificationPermissionView),
    MaterialRoute(page: AlertsAdviceView),
    MaterialRoute(page: ReportsView),
    MaterialRoute(page: PriceCalculatorView),
    MaterialRoute(page: ProductDetailView),
    MaterialRoute(page: VersionDetailView),
    MaterialRoute(page: VersionEditorView),
    MaterialRoute(page: CompareVersionsView),
    MaterialRoute(page: ProductEditorView),
    MaterialRoute(page: RecipeReadyView),
    MaterialRoute(page: SupplyDetailView),
    MaterialRoute(page: SupplyEditorView),
    MaterialRoute(page: ShoppingListView),
    MaterialRoute(page: StockCountView),
    MaterialRoute(page: PlacesView),
    MaterialRoute(page: PlaceEditorView),
    MaterialRoute(page: PlaceDetailView),
    MaterialRoute(page: PlaceReturnView),
    MaterialRoute(page: BatchDetailView),
    MaterialRoute(page: BatchEventsView),
    MaterialRoute(page: MixedSaleView),
    MaterialRoute(page: SaleDetailView),
    MaterialRoute(page: LossView),
    MaterialRoute(page: ComponentGalleryView),
  ],
)
```

Las 5 pestañas (`HomeView`, `BatchesView`, `SalesView`, `RecipesView`, `SuppliesView`) viven dentro de `ShellView` con la barra inferior `HangingTagNavBar` (2c) y badge reactivo en `Tandas`. En `RecetasApp`, la ruta inicial se resuelve dinámicamente según `OnboardingRepository.current.hasCompletedWelcome`.

---

## Estado actual de implementación

- [x] Base modular Clean Architecture + MVVM + DI por capas (`di/`) + Stacked Router.
- [x] Tema global claro y oscuro (`1b Papel de panadería`), `AppAnimations` y localización `es` / `en`.
- [x] Librería de widgets compartidos en `HookWidget` (`C01–C15` y helpers `motion/`).
- [x] Persistencia SQLite completa (`recetas.db`) y `SampleDataSeeder`.
- [x] **S01 Bienvenida** (`WelcomeView`): etiquetas animadas, CTA limpio y CTA **Ver cómo funciona la app** (sample + tour). El stack raíz evita empujar `/` debajo de `/shell-view`.
- [x] **Guía showcase (fases 1–5):** `showcaseview` + `lib/ui/guide/`. Tours multi-pantalla por segmentos (`GuideScript`): Inicio; Hornear S20→S21→S22→S23; Ventas→S31→S63; Recetas→S41; Insumos→S53; Lugares S60→S62→S63. Onboarding «Ver cómo funciona»: sample → S04 → Shell → cadena de 6 flujos → **S01 Welcome** reutilizada (`afterGuide`: textos de cierre, sin CTA del demo). Hub Guía: **si ya hay datos reales no carga sample**; al terminar/saltar un flujo del hub con sample activo se limpia el ejemplo (`.pre_sample` si hubo backup).
- [x] **S10 Inicio** (`HomeView`): `Ganancia real`, `Bolsillo` con nota dinámica, `En la calle`, `Por cobrar`, píldora viva del horno, avisos descartables, estado primera vez y targets de guía.
- [x] **S20 Tandas** (`BatchesView`): filtros por producto, secciones `En el horno`, `Falta revisar`, `Terminadas` y botón flotante `Hornear`.
- [x] **S21–S25 Flujo Hornear**: selección de producto/versión con aviso `"La última vez faltó"`, escala e ingredientes con precios congelados, etapas de horno y gastos extra, temporizador con anillo cónico y pantalla `"¡Listo!"`, y control de calidad con nota de voz (`C12`), foto (`C13`) y clonado a nueva versión.
- [x] **Fase 2B (cierre del uso diario):** **S31 Vender** (venta rápida FIFO con Deshacer), **S63 Llevar a un lugar**, **S64 Cuadre**, **S53 Compré** (con cálculo de impacto en recetas y Deshacer), más las pestañas en vivo **S30 Ventas** y **S50 Insumos**.
- [x] **Fase 3A (cargas, ajustes, avisos e inteligencia):** sistema global de cargas y espera **L1–L7** (`lib/ui/widgets/loading/`), **S02–S04** (`SettingsView`, hoja **Tasa del dólar**, `NotificationPermissionView` conectado a **S23**), actualización de **S10 Inicio** (campana y ajustes + `Ganancia real >` con selector de período en tarjeta héroe), **S11 Avisos y consejos** (`AlertsAdviceView`), **S12 Reportes** (`ReportsView`) y **S13 Calculadora de precio** (`PriceCalculatorView`).
- [x] **Fase 3B (módulo completo de Recetas `S40–S46`):** teclado decimal reutilizable (`showDecimalKeypadSheet`) y `QuantityFormat.decimal`, pestaña viva **S40 Recetas** con costo/margen por unidad, **S41 Producto**, **S42 Detalle de versión** (costo hoy + historial), **S43 Editor de versión** (clonado automático **S26** si ya tiene tandas), **S44 Comparar versiones**, **S45 Nuevo/editar producto** y **S46 Receta lista · costo y precio**.
- [x] **Soporte nativo iOS (junto a Android):** proyecto `ios/` configurado (`Info.plist` en `es`/`en` con descripciones de privacidad y orientación vertical, `LaunchScreen.storyboard` con fondo `#FFF4D6`), transición swipe-back (`AppIosPageTransitionsBuilder`), contraste global de barra de estado (`SystemUiOverlayStyle`), cierre de teclado al tocar fuera (`AppTextField`), ajuste de `SafeArea` para Home Indicator y `S02` adaptado a permisos de iOS.
- [x] **Fase 3C (Insumos `S51–S52` y Lugares `S60–S62`, `S65`):** migración SQLite v2 (`supply_conversions` y `selling_point_prices`), **S51 Detalle de insumo** (gráfica interactiva, recetas que lo usan, equivalencias e historial), **S52 Nuevo/editar insumo** (unidad de compra, equivalencias y caja de ejemplo en vivo), **S60 Lugares**, **S61 Nuevo/editar lugar** (precios por producto), **S62 Detalle de lugar** (frescura, sugerencia e historial de cuadres) y **S65 Traer de vuelta** (devolución a casa y pérdidas).
- [x] **Fase 3D (Tandas y ventas avanzadas `S27`, `S29`, `S32–S34` + integraciones nativas SO `N1–N3`, `C12`, `C13`):** migración SQLite v3–v4 (`batch_events`, `sales.sale_group_id`, `quality_checks.voice_note_path`), **S27 Detalle de tanda** (foto, ganancia, barra de distribución, nota de voz y movimientos), **S29 Cambios y percances** (5 tarjetas con impacto al costo en vivo y sincronización automática con `+5 min` del horno), **S32 Venta mixta** (reparto proporcional con candados, FIFO y Deshacer), **S33 Detalle de venta** (edición in-place y borrado seguro con respaldo), **S34 Pérdida** (en casa o en un lugar sin doble conteo y Deshacer), notificaciones locales Android/iOS (**N1** horno, **N2** cobro, **N3** frescura con enrutamiento al tocar) y plugins nativos de cámara/galería (`image_picker`) y micrófono/audio (`record` + `audioplayers`) detrás de `NotificationsRepository` y `MediaRepository`.
- [x] **Fase 4 (Almacén `S50–S55`, `S22`, `N4` + precisión contable + arranque L1 nativo):** motor unificado `SupplyCostMath`/`BatchCostMath`/`PriceMath`, SQLite v5 (`supplies.stock_quantity`, `supplies.min_stock`, `supply_movements`), descuento automático en `buy_unit` al hornear y ajuste en `S29`, **S50 Insumos** con switch `Almacén`/`Precios`, **S51 Detalle** con frasco animado, mínimo y capacidad en tandas, **S53 Compré** decimal y modo en serie, **S54 Para comprar** con lista copiable, **S55 Contar lo que hay** (con merma `count_loss` reflejada en `Ganancia real`), **S22** `"Sale del almacén"` y faltantes, notificación agrupada **N4**, íconos y splash **L1** nativos Android/iOS y captura segura de cámara/audio.
- [x] **Vibración al tocar (`AppHaptics`):** feedback háptico leve en controles táctiles (`Pressable`, botones, chips, teclado, nav) con preferencia global en **S02 Ajustes** (`hapticsEnabled`, persistida en `LocalPreferencesDt`, activa por defecto).

### Sonido iOS — causa raíz (2026-12-10)

**Síntoma:** UI sounds mudos (y a veces rutas de mic/foto que usan temp) con log:
`Couldn't resolve native function 'DOBJC_initializeApi' … Failed to load … objective_c.framework … incompatible platform (have 'iOS', need 'iOS-simulator')` (o al revés en device).

**Cadena:** `playSound` → `audioplayers` `AssetSource` → `AudioCache` → `path_provider` (temp) → `path_provider_foundation` **2.6** (FFI) → carga `objective_c.framework` (Flutter native assets).

**Causa:** ese `.framework` se embebe con **plataforma incorrecta** (binario de device en simulador o de simulador en el IPA AltStore). No es AVAudioSession ni el WAV; el player ni llega a reproducir.

**Mitigación:** `dependency_overrides: path_provider_foundation: 2.5.1` (plugin Pigeon, sin FFI; el propio changelog de 2.5.1 revierte el FFI «while FFI issues are investigated»). Tras cambiar el override: `flutter clean` y rebuild del IPA/simulador.
