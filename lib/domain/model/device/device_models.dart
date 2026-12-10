/// Tipo de destino al tocar una notificación local del sistema (N1–N3).
enum NotificationTapKind {
  /// N1: terminó una etapa o el horneado -> abrir revisión de tanda (S25).
  openQualityCheck,

  /// Tocar la notificación en vivo del horno -> abrir temporizador (S24).
  openOvenTimer,

  /// Botón «+5 min» de la notificación en vivo -> sumar y abrir S24.
  addOvenFiveMinutes,

  /// N2: toca cobrar en un lugar -> abrir Cuadrar (S64).
  openSettlement,

  /// N3: unidades envejeciendo en un lugar -> abrir Detalle de lugar (S62).
  openPlaceDetail,

  /// N4: stock bajo en almacén -> abrir lista "Para comprar" (S54).
  openShoppingList,

  /// Fallback general -> abrir Avisos y consejos (S11).
  openAlerts,
}

/// Evento emitido cuando el usuario abre la app tocando una notificación local.
class NotificationTapEvent {
  const NotificationTapEvent({required this.kind, this.targetId});

  final NotificationTapKind kind;
  final String? targetId;

  String encode() => '${kind.name}|${targetId ?? ''}';

  static NotificationTapEvent? tryDecode(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    final parts = payload.split('|');
    if (parts.isEmpty) return null;
    final kind = NotificationTapKind.values
        .where((k) => k.name == parts.first)
        .firstOrNull;
    if (kind == null) return null;
    final id = parts.length > 1 && parts[1].isNotEmpty ? parts[1] : null;
    return NotificationTapEvent(kind: kind, targetId: id);
  }
}

/// Origen de captura de foto para C13 (cámara o galería).
enum PhotoCaptureSource { camera, gallery }

/// Resultado detallado al intentar capturar o elegir una foto (C13).
enum PhotoCaptureStatus {
  success,
  cancelled,
  cameraUnavailable,
  permissionDenied,
  error,
}

/// Respuesta al intentar capturar una foto de la tanda.
class PhotoCaptureResult {
  const PhotoCaptureResult({required this.status, this.filePath});

  final PhotoCaptureStatus status;
  final String? filePath;
}

/// Estado al iniciar la grabación real de una nota de voz (C12).
enum VoiceRecordStartStatus { started, permissionDenied, unavailable }

/// Catálogo completo de efectos de sonido de panadería en `assets/sounds/`.
enum BakerySound {
  ovenBell,
  bakeryChime,
  pantryJar,
  ovenStart,
  timerPlus,
  cashRegister,
  basketBought,
  batchSaved,
  paperStamp,
  lossSoftThud,
  doughPop,
  undoWhoosh,
}
