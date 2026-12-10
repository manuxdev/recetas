// Barrel de componentes reutilizables con ViewModel propio (MVVM autónomo).
//
// Regla de ubicación (`RULES.md` §5.2 y §6):
// Cuando una pieza reutilizable tenga estado de feature o negocio, validaciones,
// carga de datos o requiera ViewModel propio (p. ej. C12 VoiceNote o C13 BatchPhoto),
// vive aquí en `lib/ui/component/[nombre]/` con:
// - `[nombre]_view.dart`
// - `[nombre]_viewmodel.dart` (registrado como `registerFactory` en `view.locator.dart`)
// - `components.dart` (exportado aquí también).
//
// TODO(S25): Agregar aquí los componentes con comportamiento C12 VoiceNote
// y C13 BatchPhoto cuando se incorporen los plugins de audio y cámara.
