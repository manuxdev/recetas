import 'dart:async';

import 'package:flutter/services.dart';

/// Intensidad de vibración táctil para elementos interactivos de la interfaz.
enum HapticStyle { none, selection, light, medium }

/// Helper centralizado para retroalimentación háptica suave en toda la app.
/// Resuelve de forma segura según la preferencia global [enabled].
abstract final class AppHaptics {
  static bool enabled = true;

  /// Clic sutil ideal para chips, pestañas y selectores.
  static void selection() {
    if (!enabled) return;
    unawaited(HapticFeedback.selectionClick());
  }

  /// Impacto ligero ideal para botones, tarjetas y casillas táctiles.
  static void tap() {
    if (!enabled) return;
    unawaited(HapticFeedback.lightImpact());
  }

  /// Impacto medio reservado para hitos destacados o confirmaciones fuertes.
  static void medium() {
    if (!enabled) return;
    unawaited(HapticFeedback.mediumImpact());
  }

  /// Envuelve un callback táctil para vibrar suavemente antes de ejecutarlo.
  /// Devuelve `null` si no hay callback para conservar el estado deshabilitado.
  static VoidCallback? wrap(VoidCallback? callback) {
    if (callback == null) return null;
    return () {
      tap();
      callback();
    };
  }

  /// Dispara la vibración correspondiente al estilo indicado.
  static void trigger(HapticStyle style) {
    switch (style) {
      case HapticStyle.none:
        return;
      case HapticStyle.selection:
        selection();
      case HapticStyle.light:
        tap();
      case HapticStyle.medium:
        medium();
    }
  }
}
