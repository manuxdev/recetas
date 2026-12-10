import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:recetas/data/datasource/device/datasources.dart';
import 'package:recetas/data/repository/device/repositories.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/onboarding/repositories.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _ScheduledRecord {
  const _ScheduledRecord({
    required this.id,
    required this.channelId,
    required this.title,
    required this.payload,
    required this.highPriorityAlarm,
    this.soundName,
  });

  final int id;
  final String channelId;
  final String title;
  final NotificationTapEvent payload;
  final bool highPriorityAlarm;
  final String? soundName;
}

class _FakeNotificationsDt implements NotificationsDt {
  final List<_ScheduledRecord> scheduled = [];
  final List<int> cancelled = [];
  final List<String> playedSounds = [];
  final StreamController<NotificationTapEvent> _ctrl =
      StreamController<NotificationTapEvent>.broadcast();

  @override
  Stream<NotificationTapEvent> get onTap => _ctrl.stream;

  @override
  Future<void> init() async {}

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<bool> requestExactAlarmPermission() async => true;

  @override
  Future<bool> areNotificationsEnabled() async => true;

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
    scheduled.add(
      _ScheduledRecord(
        id: id,
        channelId: channelId,
        title: title,
        payload: payload,
        highPriorityAlarm: highPriorityAlarm,
        soundName: soundName,
      ),
    );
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
    scheduled.add(
      _ScheduledRecord(
        id: id,
        channelId: channelId,
        title: title,
        payload: payload,
        highPriorityAlarm: highPriority,
        soundName: soundName,
      ),
    );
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
    scheduled.add(
      _ScheduledRecord(
        id: id,
        channelId: channelId,
        title: title,
        payload: payload,
        highPriorityAlarm: false,
      ),
    );
  }

  /// Simula un Android/iOS sin Live Activity: cae a la notificación fija.
  @override
  Future<bool> showLiveActivity({
    required String key,
    required String title,
    required String subtitle,
    required DateTime startedAt,
    required DateTime endsAt,
    required String doneLabel,
  }) async => false;

  final List<String> endedLiveActivities = [];

  @override
  Future<void> endLiveActivity(String key) async =>
      endedLiveActivities.add(key);

  @override
  Future<void> playSoundAsset(String assetPath) async {
    playedSounds.add(assetPath);
  }

  @override
  Future<void> cancel(int id) async => cancelled.add(id);

  @override
  Future<void> cancelAll() async => scheduled.clear();

  @override
  void dispose() => _ctrl.close();
}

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

  test(
    'NotificationTapEvent codifica y decodifica payloads N1–N3 de forma segura',
    () {
      const n1 = NotificationTapEvent(
        kind: NotificationTapKind.openQualityCheck,
        targetId: 'batch_42',
      );
      final decoded = NotificationTapEvent.tryDecode(n1.encode());
      expect(decoded, isNotNull);
      expect(decoded!.kind, NotificationTapKind.openQualityCheck);
      expect(decoded.targetId, 'batch_42');

      expect(NotificationTapEvent.tryDecode('desconocido|123'), isNull);
      expect(NotificationTapEvent.tryDecode(null), isNull);
    },
  );

  test(
    'NotificationsRepositoryImpl programa y cancela N1, N2 y N3 con canales e IDs estables',
    () async {
      final fakeDt = _FakeNotificationsDt();
      final repo = NotificationsRepositoryImpl(fakeDt);
      final future = DateTime.now().add(const Duration(minutes: 10));

      await repo.scheduleOvenTimer(
        batchId: 'batch_1',
        title: 'Listo el horno',
        body: 'Terminó horneado',
        fireAt: future,
      );
      await repo.scheduleCollectionReminder(
        sellingPointId: 'sp_esquina',
        title: 'Toca cuadrar',
        body: 'Pendiente cobro',
        fireAt: future,
      );
      await repo.scheduleAgingStockAlert(
        sellingPointId: 'sp_marta',
        title: 'Revisar frescura',
        body: 'Unidades viejas',
        fireAt: future,
      );

      expect(fakeDt.scheduled.length, 3);
      expect(fakeDt.scheduled[0].highPriorityAlarm, isTrue);
      expect(
        fakeDt.scheduled[0].payload.kind,
        NotificationTapKind.openQualityCheck,
      );
      expect(fakeDt.scheduled[1].highPriorityAlarm, isFalse);
      expect(
        fakeDt.scheduled[1].payload.kind,
        NotificationTapKind.openSettlement,
      );
      expect(
        fakeDt.scheduled[2].payload.kind,
        NotificationTapKind.openPlaceDetail,
      );

      final ovenId = fakeDt.scheduled[0].id;
      expect(fakeDt.scheduled[0].soundName, 'oven_bell');
      expect(fakeDt.scheduled[1].soundName, 'bakery_chime');
      await repo.cancelOvenTimer('batch_1');
      expect(fakeDt.cancelled, contains(ovenId));

      await repo.showOngoingOvenTimer(
        batchId: 'batch_2',
        title: 'En el horno · Panqué',
        body: 'Etapa Hornear · listo a las 11:30',
        endsAt: future,
      );
      expect(
        fakeDt.scheduled.last.payload.kind,
        NotificationTapKind.openOvenTimer,
      );
      expect(fakeDt.scheduled.last.payload.targetId, 'batch_2');
      final liveId = fakeDt.scheduled.last.id;
      await repo.cancelOngoingOvenTimer('batch_2');
      expect(fakeDt.cancelled, contains(liveId));

      await repo.notifyLowStockItems(
        supplyNames: const ['Harina', 'Mantequilla'],
        isEn: false,
      );
      expect(
        fakeDt.scheduled.last.payload.kind,
        NotificationTapKind.openShoppingList,
      );
      expect(fakeDt.scheduled.last.soundName, 'pantry_jar');
      expect(fakeDt.playedSounds, contains('sounds/pantry_jar.wav'));

      await repo.playSound(BakerySound.ovenBell);
      expect(fakeDt.playedSounds.last, 'sounds/oven_bell.wav');

      repo.dispose();
    },
  );

  test(
    'SQLite v4 persiste photoPath y voiceNotePath reales en QualityCheck',
    () async {
      final onboarding = getIt<OnboardingRepository>();
      final batchRepo = getIt<BatchRepository>();
      await onboarding.startWithSampleData();

      final all = await batchRepo.getAllBatches();
      final target = all.first;

      await batchRepo.saveQualityCheck(
        batchId: target.id,
        check: QualityCheck(
          goodUnits: 50,
          defectiveUnits: 2,
          rating: 5,
          likedTags: const ['Sabor'],
          missedTags: const [],
          nextChangeNote: 'Perfecto',
          voiceNoteDurationSec: 12,
          voiceNotePath: '/tmp/recetas_media/voice_123.m4a',
          voiceBars: const [10, 20, 15, 25],
          hasPhoto: true,
          photoPath: '/tmp/recetas_media/photo_123.jpg',
          createdAt: DateTime.now(),
        ),
      );

      final reloaded = await batchRepo.getBatchById(target.id);
      expect(
        reloaded?.qualityCheck?.photoPath,
        '/tmp/recetas_media/photo_123.jpg',
      );
      expect(
        reloaded?.qualityCheck?.voiceNotePath,
        '/tmp/recetas_media/voice_123.m4a',
      );
    },
  );
}
