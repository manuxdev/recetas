# RULES.md — Reglas obligatorias del proyecto Recetas

> Estas reglas son obligatorias. Si una decisión entra en conflicto con estas reglas, se debe priorizar este archivo por encima de cualquier preferencia implícita.

---

# 1. Regla principal

## Este proyecto NO se está reinventando en cada feature

La IA está trabajando sobre una **arquitectura modular ya definida**.

### Por lo tanto:
- **NO** debe inventar una arquitectura nueva
- **NO** debe crear una forma alternativa de hacer algo que ya existe
- **NO** debe duplicar infraestructura ni widgets ya resueltos
- **NO** debe asumir dependencias o clases inexistentes como si ya estuvieran implementadas

---

# 2. Principio de extensión, no reinvención

Siempre que se agregue una nueva feature, pantalla, componente o flujo:

## La IA debe:
- extender la arquitectura existente
- reutilizar repositorios, data sources, mixins, tokens y widgets existentes
- seguir el orden de capas definido
- respetar naming, estructura y barrels

## La IA NO debe:
- crear patrones paralelos
- "simplificar" la arquitectura saltándose capas
- meter lógica de negocio o persistencia en la UI
- acceder a `SharedPreferences`, SQLite (`sqflite`) o futuros clientes HTTP directo desde UI o ViewModels

---

# 3. Arquitectura obligatoria

Este proyecto usa:
- **Clean Architecture**
- **MVVM**
- **Stacked** (`BaseViewModel`, `IndexTrackingViewModel`, `StackedRouter`)
- **GetIt** (`lib/di/`, instancia global `getIt`)
- **flutter_hooks** (`HookWidget` para estado local solo de UI)
- **Persistencia local modular** (`LocalPreferencesDt` hoy, futuro SQLite y eventual API REST / Sync)

### Flujo obligatorio
```text
View → ViewModel → Repository → DataSource → (LocalPreferencesDt | SQLite | Archivos locales | futuro API REST / Sync)
```

La capa que la UI ve es siempre la misma: **`Repository`**. Si el día de mañana se agrega un backend REST o sincronización remota, solo se agregan o reemplazan DataSources y Repositories en `data/` y su registro en `di/data.locator.dart`, sin tocar `domain/` ni `ui/`.

### Nunca violar este flujo.

---

# 4. Reglas por capa

## 4.1 View (`ui/screen/` y `ui/component/`)
La View:
- solo representa estado
- solo renderiza UI
- puede disparar acciones del ViewModel
- no contiene lógica de negocio ni acceso a datos

### La View NO debe:
- usar `SharedPreferences`, `sqflite`, `http`, `dio` o SDKs de plataforma directo
- contener parsing de datos ni resolver reglas de negocio
- acceder a repositorios o datasources directamente

---

## 4.2 ViewModel
El ViewModel:
- contiene lógica de presentación
- orquesta acciones de la pantalla
- usa repositories de `domain/repository/`
- maneja loading (`runBusyFuture` / `setBusy`), errores y navegación (`NavigatorMixin`)

### El ViewModel NO debe:
- acceder directo a DataSources, `SharedPreferences`, SQLite o clientes HTTP
- parsear mapas/JSON crudos manualmente
- depender de `BuildContext` o `Widgets`

---

## 4.3 Repository (`domain/repository/` + `data/repository/`)
El Repository:
- define su contrato abstracto en `domain/repository/[feature]/`
- implementa la lógica en `data/repository/[feature]/`
- orquesta reglas del caso de uso y coordina DataSources
- consume DTOs del DataSource y delega el mapeo a dominio en `dto.toDomain()` / `Dto.fromDomain()` (ver §4.5)

### El Repository NO debe:
- tocar Widgets/UI, navegar ni mostrar mensajes
- mapear manualmente campo por campo fuera del DTO

---

## 4.4 DataSource (`data/datasource/`)
El DataSource:
- es la única capa que habla con la fuente de datos (`LocalPreferencesDt`, futuro SQLite, archivos locales o API REST)
- conoce keys de preferencias, esquemas de tablas y contratos de endpoints
- devuelve y recibe DTOs o tipos primitivos

### El DataSource NO debe:
- contener lógica de negocio compleja
- navegar, mostrar mensajes o depender de Widgets
- devolver entidades de dominio directamente cuando exista DTO (el mapeo vive en el DTO)

---

## 4.5 Mapeo DTO ↔ Dominio

Los DTOs viven en `data/model/[feature]/`. Los modelos de dominio viven en `domain/model/[feature]/` (Dart puro, sin imports de Flutter UI).
La conversión entre ambos **siempre** se encapsula en el propio DTO.

### Obligatorio
- todo DTO que alimente la capa de dominio debe exponer `toDomain()`
- todo DTO que se construya desde dominio para persistir o enviar debe exponer `factory ...Dto.fromDomain(...)`
- el DTO importa el modelo de dominio (`data → domain`); el dominio **nunca** importa DTOs ni paquetes de Flutter UI
- el Repository invoca `dto.toDomain()` y `...Dto.fromDomain(...)`; no reconstruye el modelo campo a campo
- el parsing (`fromMap`/`toMap`, `fromJson`/`toJson`) vive en el DTO

### Prohibido
- mapear DTO → dominio en Repository, ViewModel o View
- pasar `Map<String, Object?>` o JSON crudo más allá del DataSource
- definir modelos de dominio dentro de archivos DTO o viceversa

---

# 5. UI — Regla de ubicación correcta

La IA debe decidir correctamente si algo va en:
- `ui/screen/`
- `ui/component/`
- `ui/widgets/`
- `ui/theme/`
- `ui/base/`

## 5.1 `ui/screen/`
Usar `screen/` si es una pantalla completa o pestaña con ruta/navegación o feature principal.
Cada carpeta debe tener:
- `[feature]_view.dart`
- `[feature]_viewmodel.dart`
- `screens.dart` (barrel)

## 5.2 `ui/component/`
Usar `component/` si el elemento es reutilizable **y** tiene estado de feature/negocio encapsulado que requiera `ViewModel` propio (por ejemplo, futuros `C12 VoiceNote` o `C13 BatchPhoto`).
Debe tener:
- `[component]_view.dart`
- `[component]_viewmodel.dart` (registrado como `registerFactory` en `di/view.locator.dart`)
- `components.dart` (barrel)

El component resuelve su propio ViewModel vía `getIt<...>()` y recibe su configuración por constructor.

## 5.3 `ui/widgets/`
Usar `widgets/` si es reutilizable, principalmente visual y **no** necesita lógica de feature ni ViewModel.
- Todos deben exportarse en `ui/widgets/widgets.dart`.
- Los helpers de movimiento reutilizables viven en `ui/widgets/motion/` y se exportan en `ui/widgets/widgets.dart`.

## 5.4 `ui/theme/`
Toda configuración visual global vive aquí y se exporta en `ui/theme/theme.dart`:
- `AppPalette` (claro/oscuro, sin `ColorScheme.fromSeed`)
- `AppTokens` (`ThemeExtension` con sombras duras, `borderWidth`, `navBand`, `successContainer`, etc.)
- `AppTextStyles` + `AppTextThemeX` (fuente variable `BricolageGrotesque` con `fontVariations`)
- `AppAnimations` + `AppPageTransitionsBuilder` (ver §5.6)
- `AppSpacing`, `AppRadius`, `AppShadows`, `AppTheme`, `ui_helper.dart`

### Regla crítica
Nunca hardcodear hexadecimales, tamaños mágicos ni `TextStyle` sueltos en pantallas o widgets; usar `context.colors`, `context.tokens`, `context.text`, `AppSpacing`, `AppRadius` y `ui_helper.dart`.

## 5.5 Estado local de UI — `HookWidget` vs `StatefulWidget`
Siempre que un widget necesite **estado local solo de presentación** (animaciones, pulsación, visibilidad, timers visuales, controllers locales), usar **`HookWidget`** (`flutter_hooks`).
- Prohibido crear `StatefulWidget` para estado local de UI cuando `HookWidget` cubra el caso.

## 5.6 Animaciones — `AppAnimations`
Toda duración y curva de animación vive en **`lib/ui/theme/app_animations.dart`** (`AppAnimations`) y se consume vía `context.animations` (`AppAnimations.of(context)`), lo que garantiza el fallback automático a fundidos cuando `MediaQuery.disableAnimationsOf(context)` está activo.
- **Prohibido** hardcodear `Duration(milliseconds: ...)` o `Curves.*` de animación inline en Views o widgets.
- Los tiempos que **no son animación** (intervalos de refresco de reloj de 1 s, parpadeo de cursor, duración de snackbar de Deshacer) quedan en constantes comentadas explicando por qué no van en `AppAnimations`.

---

# 6. Regla de decisión: widget vs component

- Si tiene estado de feature/negocio, validaciones, acceso a repositorios, carga de datos o requiere `ViewModel` → **`ui/component/`**.
- Si es visual, composicional o solo tiene estado local de UI (animación, hover/press, timer visual) → **`ui/widgets/`** con **`HookWidget`**.

---

# 7. Barrels e imports — OBLIGATORIO

Cada capa y módulo mantiene su barrel y los consumidores externos importan **a través del barrel**:
- `core/core.dart`, `core/formatters/formatters.dart`
- `data/datasource/[feature]/datasources.dart`
- `data/model/[feature]/models.dart`
- `data/repository/[feature]/repositories.dart`
- `domain/model/[feature]/models.dart`
- `domain/repository/[feature]/repositories.dart`
- `di/di.dart`
- `ui/base/base.dart`
- `ui/theme/theme.dart`
- `ui/widgets/widgets.dart`
- `ui/component/components.dart` (y `ui/component/[component]/components.dart`)
- `ui/screen/[feature]/screens.dart`

Dentro de la misma carpeta del módulo sí se permite importar archivos hermanos para evitar dependencias circulares con su propio barrel.

---

# 8. Almacenamiento local y futuro backend

- Toda persistencia clave-valor pasa por **`LocalPreferencesDt`** (`LocalPreferencesImplDt`), **nunca** por `SharedPreferences` directo desde UI, ViewModels o Repositories.
- Cuando se integre SQLite o un backend remoto/sync, se crearán los DataSources en `data/datasource/` y las implementaciones de Repository en `data/repository/`, registrados en `di/data.locator.dart`.

---

# 9. Idioma, formato de dinero y accesibilidad

- Todo texto visible al usuario va en `lib/l10n/app_es.arb` y `lib/l10n/app_en.arb`, regenerado con `flutter gen-l10n` y leído vía `context.l10n`.
- Español en forma `tú`, lenguaje llano sin jerga contable (`Gasté`, `Me entró`, `Gané`).
- Todo monto monetario usa `MoneyFormat` (`−` U+2212 en negativos, nunca guion; `+` en positivos; color + flecha + signo).
- Toda entrada numérica (dinero, precios, cantidades) usa `AppAmountField`, `AppStepper` o `showNumericKeypadSheet`, no el teclado del sistema.
- Objetivos táctiles >= 48 dp (`AppSpacing.minTouch48`); nunca usar alturas fijas en cajas con texto (`minHeight`).

---

# 10. DI (`lib/di/`) y Naming

| Capa | Sufijo / Registro | Ejemplo |
|---|---|---|
| DataSource interfaz | `[Feature]Dt` (`registerSingleton` / `registerLazySingleton`) | `SettingsDt` |
| DataSource impl | `[Feature]ImplDt` | `SettingsImplDt` |
| Repository interfaz | `[Feature]Repository` (`registerLazySingleton`) | `SettingsRepository` |
| Repository impl | `[Feature]RepositoryImpl` | `SettingsRepositoryImpl` |
| DTO | `[Feature]Dto` (`toDomain()` / `fromDomain()`) | `SettingsDto` |
| ViewModel | `[Feature]ViewModel` (`registerFactory`) | `HomeViewModel` |
| View | `[Feature]View` | `HomeView` |

- La interfaz abstracta **nunca** comparte archivo con su implementación (`[feature]_datasource.dart` separado de `[feature]_datasource_impl.dart`).
- Orden de inicialización en `di/locator.dart`: `appLocator()` → `await dataLocator()` → `domainLocator()` → `viewLocator()`.

---

# 11. Comentarios del código — Obligatorio en español

Todo comentario (`//`, `///`, `/* */`, `TODO`) que se escriba o actualice debe estar en **español** y explicar el *porqué* o el contrato no obvio. Los identificadores (clases, métodos, variables y claves `.arb`) se mantienen en inglés.

---

# 12. Assets y recursos fijos

No usar rutas literales sueltas para fuentes, imágenes o íconos de recursos. Todo path y nombre de familia vive en **`AssetsHelper`** (`lib/core/assets/assets_helper.dart`).
