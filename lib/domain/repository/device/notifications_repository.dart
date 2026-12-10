import 'package:recetas/domain/model/device/models.dart';

/// Contrato de dominio para notificaciones locales (N1 horno, N2 cobros, N3 frescura, N4 stock).
abstract class NotificationsRepository {
  /// Emite eventos cuando el usuario toca una notificación del sistema.
  Stream<NotificationTapEvent> get onTap;

  /// Inicializa canales locales (Android) y presentación en primer plano (iOS).
  Future<void> init();

  /// Solicita permiso nativo de notificaciones al sistema operativo.
  Future<bool> requestPermissions();

  /// Solicita permiso de alarmas exactas en Android (en iOS devuelve `true`).
  Future<bool> requestExactAlarmPermission();

  /// Consulta al sistema operativo si los avisos están habilitados realmente.
  Future<bool> areNotificationsEnabled();

  /// N1: Programa la alarma local para el fin de la etapa actual del horno.
  Future<void> scheduleOvenTimer({
    required String batchId,
    required String title,
    required String body,
    required DateTime fireAt,
  });

  /// Muestra el horno en marcha fuera de la app: Live Activity en iPhone
  /// (si está disponible) o notificación fija con cuenta regresiva.
  Future<void> showOngoingOvenTimer({
    required String batchId,
    required String title,
    required String body,
    required DateTime endsAt,
    DateTime? startedAt,
    String? doneLabel,
    String? addMinutesLabel,
  });

  /// Cancela la notificación en curso (y la Live Activity) del horno.
  Future<void> cancelOngoingOvenTimer(String batchId);

  /// Emite el aviso inmediato de fin de etapa cuando vence dentro de la app.
  Future<void> showOvenFinishedNow({
    required String batchId,
    required String title,
    required String body,
  });

  /// Cancela la alarma N1 de una tanda específica.
  Future<void> cancelOvenTimer(String batchId);

  /// N2: Programa recordatorio de cobro pendiente para un lugar.
  Future<void> scheduleCollectionReminder({
    required String sellingPointId,
    required String title,
    required String body,
    required DateTime fireAt,
  });

  /// Cancela el recordatorio N2 de un lugar.
  Future<void> cancelCollectionReminder(String sellingPointId);

  /// N3: Programa aviso de frescura para unidades viejas en un lugar.
  Future<void> scheduleAgingStockAlert({
    required String sellingPointId,
    required String title,
    required String body,
    required DateTime fireAt,
  });

  /// Cancela el aviso N3 de un lugar.
  Future<void> cancelAgingStockAlert(String sellingPointId);

  /// N4: Muestra una única notificación agrupada cuando hay insumos bajo mínimo.
  Future<void> showLowStockAlert({required String title, required String body});

  /// Formatea y dispara N4 + sonido de panadería si hay insumos bajo mínimo.
  Future<void> notifyLowStockItems({
    required List<String> supplyNames,
    required bool isEn,
  });

  /// Reproduce un efecto de sonido de panadería dentro de la app.
  Future<void> playSound(BakerySound sound);

  /// Cancela todas las notificaciones programadas por la app.
  Future<void> cancelAll();

  void dispose();
}
