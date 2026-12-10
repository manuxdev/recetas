import 'dart:async';
import 'dart:developer' as developer;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:recetas/data/datasource/device/app_audio_session.dart';
import 'package:recetas/data/datasource/device/notifications_datasource.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Implementación nativa Android + iOS de [NotificationsDt] usando
/// `flutter_local_notifications` y sonidos de panadería con degradación segura
/// en entornos sin plugin (tests).
class NotificationsImplDt implements NotificationsDt {
  NotificationsImplDt({
    FlutterLocalNotificationsPlugin? plugin,
    bool enabled = true,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _enabled = enabled;

  static const String ovenChannelId = 'recetas_oven_timer_v2';
  static const String ovenChannelName = 'Alarma del horno';
  static const String ovenChannelDesc =
      'Avisos exactos cuando termina una etapa de horneado.';

  static const String businessChannelId = 'recetas_business_alerts_v2';
  static const String businessChannelName = 'Avisos de panadería';
  static const String businessChannelDesc =
      'Recordatorios de cobros, frescura e insumos por debajo del mínimo.';

  static const String ovenLiveChannelId = 'recetas_oven_live_v1';
  static const String ovenLiveChannelName = 'Horno en marcha';
  static const String ovenLiveChannelDesc =
      'Muestra la cuenta regresiva activa de la tanda que está en el horno.';

  static const String pantryChannelId = 'recetas_pantry_alerts_v1';
  static const String pantryChannelName = 'Almacén bajo mínimo';
  static const String pantryChannelDesc =
      'Avisos cuando algún insumo baja de su mínimo.';

  /// Acción «+5 min» de la notificación fija del horno (Android).
  static const String ovenAddMinutesActionId = 'oven_add_5';

  static const MethodChannel _liveActivityChannel = MethodChannel(
    'recetas/live_activity',
  );

  final FlutterLocalNotificationsPlugin _plugin;
  final bool _enabled;
  bool _liveActivityAvailable = true;
  final StreamController<NotificationTapEvent> _tapController =
      StreamController<NotificationTapEvent>.broadcast();

  AudioPlayer? _audioPlayer;
  bool _initialized = false;
  bool _pluginAvailable = true;

  @override
  Stream<NotificationTapEvent> get onTap => _tapController.stream;

  @override
  Future<void> init() async {
    if (_initialized || !_enabled || kIsWeb) return;
    _initialized = true;

    try {
      tz_data.initializeTimeZones();
    } catch (_) {
      // Zonas horarias ya inicializadas o no disponibles.
    }

    // Sesión de parlante desde el arranque (AltStore / post-cámara).
    await AppAudioSession.ensurePlayback();

    try {
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        macOS: darwinSettings,
      );

      await _plugin.initialize(
        settings,
        onDidReceiveNotificationResponse: _handleResponse,
      );

      await _createAndroidChannels();

      // Revisar si la app se lanzó tocando una notificación pendiente.
      final launchDetails = await _plugin.getNotificationAppLaunchDetails();
      if (launchDetails != null &&
          launchDetails.didNotificationLaunchApp &&
          launchDetails.notificationResponse != null) {
        _handleResponse(launchDetails.notificationResponse!);
      }
    } on MissingPluginException {
      _pluginAvailable = false;
    } on PlatformException {
      _pluginAvailable = false;
    } catch (_) {
      _pluginAvailable = false;
    }
  }

  Future<void> _createAndroidChannels() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return;

    await android.createNotificationChannel(
      const AndroidNotificationChannel(
        ovenChannelId,
        ovenChannelName,
        description: ovenChannelDesc,
        importance: Importance.max,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('oven_bell'),
        enableVibration: true,
      ),
    );
    await android.createNotificationChannel(
      const AndroidNotificationChannel(
        businessChannelId,
        businessChannelName,
        description: businessChannelDesc,
        importance: Importance.high,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('bakery_chime'),
        enableVibration: true,
      ),
    );
    await android.createNotificationChannel(
      const AndroidNotificationChannel(
        ovenLiveChannelId,
        ovenLiveChannelName,
        description: ovenLiveChannelDesc,
        importance: Importance.low,
        playSound: false,
        enableVibration: false,
      ),
    );
    await android.createNotificationChannel(
      const AndroidNotificationChannel(
        pantryChannelId,
        pantryChannelName,
        description: pantryChannelDesc,
        importance: Importance.high,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('pantry_jar'),
        enableVibration: true,
      ),
    );
  }

  void _handleResponse(NotificationResponse response) {
    var event = NotificationTapEvent.tryDecode(response.payload);
    if (event != null && response.actionId == ovenAddMinutesActionId) {
      event = NotificationTapEvent(
        kind: NotificationTapKind.addOvenFiveMinutes,
        targetId: event.targetId,
      );
    }
    if (event != null && !_tapController.isClosed) {
      _tapController.add(event);
    }
  }

  @override
  Future<bool> requestPermissions() async {
    if (!_enabled || kIsWeb || !_pluginAvailable) return true;
    await init();
    if (!_pluginAvailable) return true;

    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android != null) {
        final granted = await android.requestNotificationsPermission();
        return granted ?? true;
      }

      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      if (ios != null) {
        final granted = await ios.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
      return true;
    } on MissingPluginException {
      _pluginAvailable = false;
      return true;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> requestExactAlarmPermission() async {
    if (!_enabled || kIsWeb || !_pluginAvailable) return true;
    await init();
    if (!_pluginAvailable) return true;

    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android != null) {
        final granted = await android.requestExactAlarmsPermission();
        return granted ?? true;
      }
      return true;
    } on MissingPluginException {
      _pluginAvailable = false;
      return true;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> areNotificationsEnabled() async {
    if (!_enabled || kIsWeb || !_pluginAvailable) return false;
    await init();
    if (!_pluginAvailable) return false;

    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android != null) {
        return await android.areNotificationsEnabled() ?? false;
      }

      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      if (ios != null) {
        final perms = await ios.checkPermissions();
        return perms?.isEnabled ?? false;
      }
      return true;
    } on MissingPluginException {
      _pluginAvailable = false;
      // Sin plugin no asumimos permiso concedido (rompe el primer S04).
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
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
  }) async {
    if (!_enabled || kIsWeb || !_pluginAvailable) return;
    await init();
    if (!_pluginAvailable) return;

    final now = DateTime.now();
    final safeFireAt = fireAt.isAfter(now.add(const Duration(seconds: 2)))
        ? fireAt
        : now.add(const Duration(seconds: 2));

    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: highPriorityAlarm ? Importance.max : Importance.high,
      priority: highPriorityAlarm ? Priority.max : Priority.high,
      category: highPriorityAlarm
          ? AndroidNotificationCategory.alarm
          : AndroidNotificationCategory.reminder,
      playSound: true,
      sound: soundName != null
          ? RawResourceAndroidNotificationSound(soundName)
          : null,
      enableVibration: true,
    );

    final iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBanner: true,
      presentList: true,
      presentBadge: true,
      presentSound: true,
      sound: soundName != null ? '$soundName.wav' : null,
      interruptionLevel: highPriorityAlarm
          ? InterruptionLevel.timeSensitive
          : InterruptionLevel.active,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
      macOS: iosDetails,
    );

    try {
      final scheduledTz = tz.TZDateTime.from(safeFireAt.toUtc(), tz.UTC);
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduledTz,
        details,
        androidScheduleMode: highPriorityAlarm
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        payload: payload.encode(),
      );
    } on MissingPluginException {
      _pluginAvailable = false;
    } on PlatformException {
      // Reintento inexacto si el teléfono bloqueó alarmas exactas en Android 12+.
      try {
        final scheduledTz = tz.TZDateTime.from(safeFireAt.toUtc(), tz.UTC);
        await _plugin.zonedSchedule(
          id,
          title,
          body,
          scheduledTz,
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: payload.encode(),
        );
      } catch (_) {}
    } catch (_) {}
  }

  @override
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
  }) async {
    if (!_enabled || kIsWeb || !_pluginAvailable) return;
    await init();
    if (!_pluginAvailable) return;

    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: highPriority ? Importance.max : Importance.high,
      priority: highPriority ? Priority.max : Priority.high,
      category: highPriority
          ? AndroidNotificationCategory.alarm
          : AndroidNotificationCategory.reminder,
      playSound: true,
      sound: soundName != null
          ? RawResourceAndroidNotificationSound(soundName)
          : null,
      enableVibration: true,
    );
    final iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBanner: true,
      presentList: true,
      presentBadge: true,
      presentSound: true,
      sound: soundName != null ? '$soundName.wav' : null,
      interruptionLevel: highPriority
          ? InterruptionLevel.timeSensitive
          : InterruptionLevel.active,
    );
    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
      macOS: iosDetails,
    );

    try {
      await _plugin.show(id, title, body, details, payload: payload.encode());
    } on MissingPluginException {
      _pluginAvailable = false;
    } catch (_) {}
  }

  @override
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
  }) async {
    if (!_enabled || kIsWeb || !_pluginAvailable) return;
    await init();
    if (!_pluginAvailable) return;

    final remainingMs = endsAt.difference(DateTime.now()).inMilliseconds;
    if (remainingMs <= 0) return;

    final actions = addMinutesLabel == null
        ? null
        : <AndroidNotificationAction>[
            // Abre la app para sumar con la base y los avisos ya inicializados.
            AndroidNotificationAction(
              ovenAddMinutesActionId,
              addMinutesLabel,
              showsUserInterface: true,
              cancelNotification: false,
            ),
          ];

    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.low,
      priority: Priority.low,
      category: AndroidNotificationCategory.progress,
      ongoing: true,
      autoCancel: false,
      onlyAlertOnce: true,
      playSound: false,
      enableVibration: false,
      usesChronometer: true,
      chronometerCountDown: true,
      when: endsAt.millisecondsSinceEpoch,
      showWhen: true,
      timeoutAfter: remainingMs,
      actions: actions,
    );

    // En iOS se publica sin alerta invasiva en el Centro de notificaciones para
    // mantener visible el temporizador hasta que finalice la etapa.
    const iosDetails = DarwinNotificationDetails(
      presentAlert: false,
      presentBanner: false,
      presentList: true,
      presentSound: false,
      interruptionLevel: InterruptionLevel.passive,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
      macOS: iosDetails,
    );

    try {
      await _plugin.show(id, title, body, details, payload: payload.encode());
    } on MissingPluginException {
      _pluginAvailable = false;
    } catch (_) {}
  }

  @override
  Future<bool> showLiveActivity({
    required String key,
    required String title,
    required String subtitle,
    required DateTime startedAt,
    required DateTime endsAt,
    required String doneLabel,
  }) async {
    if (!_enabled ||
        kIsWeb ||
        defaultTargetPlatform != TargetPlatform.iOS ||
        !_liveActivityAvailable) {
      return false;
    }
    try {
      final shown = await _liveActivityChannel.invokeMethod<bool>('show', {
        'key': key,
        'title': title,
        'subtitle': subtitle,
        'startedAt': startedAt.millisecondsSinceEpoch / 1000,
        'endsAt': endsAt.millisecondsSinceEpoch / 1000,
        'doneLabel': doneLabel,
      });
      return shown ?? false;
    } on MissingPluginException {
      _liveActivityAvailable = false;
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> endLiveActivity(String key) async {
    if (!_enabled ||
        kIsWeb ||
        defaultTargetPlatform != TargetPlatform.iOS ||
        !_liveActivityAvailable) {
      return;
    }
    try {
      await _liveActivityChannel.invokeMethod<void>('end', {'key': key});
    } on MissingPluginException {
      _liveActivityAvailable = false;
    } catch (_) {}
  }

  @override
  Future<void> playSoundAsset(String assetPath) async {
    if (!_enabled || kIsWeb) return;
    try {
      await AppAudioSession.ensurePlayback();
      var player = _audioPlayer;
      if (player == null) {
        player = AudioPlayer();
        _audioPlayer = player;
      }
      await player.stop();
      await player.play(AssetSource(assetPath));
    } catch (e) {
      developer.log(
        'No sonó $assetPath (reintento con player nuevo): $e',
        name: 'NotificationsImplDt',
      );
      // Tras cámara/micrófono el player a veces queda inválido: recrear.
      try {
        await _audioPlayer?.dispose();
      } catch (_) {}
      _audioPlayer = null;
      try {
        await AppAudioSession.ensurePlayback();
        final player = _audioPlayer = AudioPlayer();
        await player.play(AssetSource(assetPath));
      } catch (e2) {
        developer.log(
          'Reintento falló $assetPath: $e2',
          name: 'NotificationsImplDt',
        );
      }
    }
  }

  @override
  Future<void> cancel(int id) async {
    if (!_enabled || kIsWeb || !_pluginAvailable) return;
    try {
      await _plugin.cancel(id);
    } on MissingPluginException {
      _pluginAvailable = false;
    } catch (_) {}
  }

  @override
  Future<void> cancelAll() async {
    if (_enabled &&
        !kIsWeb &&
        defaultTargetPlatform == TargetPlatform.iOS &&
        _liveActivityAvailable) {
      try {
        await _liveActivityChannel.invokeMethod<void>('endAll');
      } on MissingPluginException {
        _liveActivityAvailable = false;
      } catch (_) {}
    }
    if (!_enabled || kIsWeb || !_pluginAvailable) return;
    try {
      await _plugin.cancelAll();
    } on MissingPluginException {
      _pluginAvailable = false;
    } catch (_) {}
  }

  @override
  void dispose() {
    _audioPlayer?.dispose();
    if (!_tapController.isClosed) {
      _tapController.close();
    }
  }
}
