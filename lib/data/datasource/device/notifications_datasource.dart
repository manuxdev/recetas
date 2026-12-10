import 'package:recetas/domain/model/device/models.dart';

/// Contrato de fuente de datos para notificaciones locales del sistema (N1–N4).
abstract class NotificationsDt {
  Stream<NotificationTapEvent> get onTap;

  Future<void> init();

  Future<bool> requestPermissions();

  Future<bool> requestExactAlarmPermission();

  Future<bool> areNotificationsEnabled();

  Future<void> schedule({
    required int id,
    required String channelId,
    required String channelName,
    required String channelDescription,
    required String title,
    required String body,
    required DateTime fireAt,
    required NotificationTapEvent payload,
    required bool highPriorityAlarm,
    String? soundName,
  });

  Future<void> showNow({
    required int id,
    required String channelId,
    required String channelName,
    required String channelDescription,
    required String title,
    required String body,
    required NotificationTapEvent payload,
    bool highPriority = false,
    String? soundName,
  });

  Future<void> showOngoingCountdown({
    required int id,
    required String channelId,
    required String channelName,
    required String channelDescription,
    required String title,
    required String body,
    required DateTime endsAt,
    required NotificationTapEvent payload,
    String? addMinutesLabel,
  });

  /// Inicia o actualiza la Live Activity del horno (iOS 16.1+).
  /// Devuelve `false` si el sistema no la soporta o está desactivada.
  Future<bool> showLiveActivity({
    required String key,
    required String title,
    required String subtitle,
    required DateTime startedAt,
    required DateTime endsAt,
    required String doneLabel,
  });

  Future<void> endLiveActivity(String key);

  Future<void> playSoundAsset(String assetPath);

  Future<void> cancel(int id);

  Future<void> cancelAll();

  void dispose();
}
