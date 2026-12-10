# AGENTS.md — Recetas (Clean Architecture + Stacked MVVM)

> Lee **`RULES.md`** y **`CONTEXT.md`** antes de agregar o modificar cualquier feature.
> En caso de conflicto de convenciones, **`RULES.md`** tiene prioridad.

## Stack & Environment
- **Flutter**: `3.38.10` (Dart `3.10.9`), fijado en `.fvmrc`.
  - Ruta local del SDK: `/Users/manu/fvm/versions/3.38.10/bin/flutter` (y `dart` en el mismo directorio).
- **Plataforma**: Android e iOS (`PRODUCT.md`).
- **Arquitectura**: Clean Architecture + Stacked MVVM + GetIt (`lib/di/`) + `flutter_hooks`.
- **Localizaciones**: `flutter_localizations` + `gen-l10n` (`es` plantilla + `en`), salida en `lib/l10n/gen/`.
- **Tipografía e Íconos**: Fuente variable empaquetada `BricolageGrotesque` (centralizada en `AssetsHelper`) + `material_symbols_icons` (`Symbols.*_rounded`).

## Estructura obligatoria (`lib/`)
```text
lib/
  main.dart                 # Inicializa DI (initializeDI) y arranca RecetasApp
  app/                      # @StackedApp (app.dart), app.router.dart generado, RecetasApp/AppViewModel
  core/                     # AssetsHelper, BuildContextX, MoneyFormat, QuantityFormat (barrel: core.dart)
  data/
    datasource/             # [Feature]Dt + [Feature]ImplDt (archivos separados) + datasources.dart
    model/                  # [Feature]Dto con toDomain() / fromDomain() + models.dart
    repository/             # [Feature]RepositoryImpl + repositories.dart
  di/                       # locator.dart, app.locator.dart, data.locator.dart, domain.locator.dart, view.locator.dart (barrel: di.dart)
  domain/
    model/                  # Entidades puras en Dart + models.dart
    repository/             # Contratos abstractos [Feature]Repository + repositories.dart
  l10n/                     # app_es.arb (plantilla), app_en.arb, gen/
  ui/
    base/                   # NavigatorMixin, BottomSheetMixin, mappers UI↔Dominio (barrel: base.dart)
    component/              # Componentes reutilizables con ViewModel propio (barrel: components.dart)
    screen/                 # Pantallas completas (*_view.dart, *_viewmodel.dart, screens.dart)
    theme/                  # AppPalette, AppTokens, AppTextStyles, AppAnimations, AppTheme, ui_helper (barrel: theme.dart)
    widgets/                # Widgets visuales reutilizables en HookWidget + motion/ (barrel: widgets.dart)
```

## Reglas no negociables (resumen de `RULES.md`)
1. **Flujo estricto de capas**: `View → ViewModel → Repository → DataSource → (LocalPreferencesDt | SQLite | futuro API REST)`. Views y ViewModels nunca acceden directo a `SharedPreferences`, `sqflite` o clientes HTTP.
2. **DTO ↔ Dominio**: `domain/` es Dart puro (sin DTOs ni UI). Todo mapeo vive en `toDomain()` / `fromDomain()` del DTO en `data/model/`.
3. **Interfaz vs Impl y Barrels**: toda abstracción (`*Dt`, `*Repository`) va en archivo separado de su implementación (`*ImplDt`, `*RepositoryImpl`). Importar siempre mediante el barrel correspondiente (`theme.dart`, `widgets.dart`, `screens.dart`, `di.dart`, `core.dart`, `base.dart`, `models.dart`, `datasources.dart`, `repositories.dart`).
4. **UI (`HookWidget`, `AppAnimations` y Tokens)**:
   - Estado local solo visual → `HookWidget` (`flutter_hooks`), nunca `StatefulWidget`.
   - Toda animación usa `AppAnimations` / `context.animations` (respeta `MediaQuery.disableAnimationsOf`); nunca `Duration` o `Curves.*` de animación inline.
   - Nunca hardcodear colores hex, estilos crudos ni rutas de assets (`AssetsHelper`).
   - Revisar `lib/ui/widgets/widgets.dart` y `lib/ui/component/components.dart` antes de crear piezas nuevas. Toda entrada numérica usa `AppAmountField` / `AppStepper` / `showNumericKeypadSheet`.
5. **Multilenguaje, Dinero y Comentarios**:
   - Todo texto visible va en `app_es.arb` y `app_en.arb` (`context.l10n`). Español en `tú`, palabras llanas.
   - Negativos siempre con `−` (`U+2212`) vía `MoneyFormat`, más flecha + color.
   - Todo comentario en el código (`//`, `///`, `TODO`) se escribe en **español**.

## Comandos
```bash
# Regenerar router de Stacked tras editar lib/app/app.dart
/Users/manu/fvm/versions/3.38.10/bin/dart run build_runner build --delete-conflicting-outputs

# Regenerar localizaciones tras editar lib/l10n/*.arb
/Users/manu/fvm/versions/3.38.10/bin/flutter gen-l10n

# Análisis estático y tests
/Users/manu/fvm/versions/3.38.10/bin/flutter analyze
/Users/manu/fvm/versions/3.38.10/bin/flutter test

# Compilar APK debug (Android) y app iOS sin firma
/Users/manu/fvm/versions/3.38.10/bin/flutter build apk --debug
/Users/manu/fvm/versions/3.38.10/bin/flutter build ios --no-codesign
```
