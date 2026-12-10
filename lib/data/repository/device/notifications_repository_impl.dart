import 'package:recetas/core/core.dart';
import 'package:recetas/data/datasource/device/datasources.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:recetas/domain/repository/device/repositories.dart';

/// Implementación de [NotificationsRepository] con canales separados para horno (N1),
/// actividad viva en curso del temporizador y recordatorios del negocio (N2–N4).
class NotificationsRepositoryImpl implements NotificationsRepository {
  NotificationsRepositoryImpl(this._datasource);

  static const String _ovenSound = 'oven_bell';
  static const String _chimeSound = 'bakery_chime';
  static const String _pantrySound = 'pantry_jar';

  final NotificationsDt _datasource;

  int _stableId(String key) => key.hashCode & 0x7FFFFFFF;

  @override
  Stream<NotificationTapEvent> get onTap => _datasource.onTap;

  @override
  Future<void> init() => _datasource.init();

  @override
  Future<bool> requestPermissions() => _datasource.requestPermissions();

  @override
  Future<bool> requestExactAlarmPermission() =>
      _datasource.requestExactAlarmPermission();

  @override
  Future<bool> areNotificationsEnabled() =>
      _datasource.areNotificationsEnabled();

  @override
  Future<void> scheduleOvenTimer({
    required String batchId,
    required String title,
    required String body,
    required DateTime fireAt,
  }) {
    return _datasource.schedule(
      id: _stableId('n1_oven_$batchId'),
      channelId: NotificationsImplDt.ovenChannelId,
      channelName: NotificationsImplDt.ovenChannelName,
      channelDescription: NotificationsImplDt.ovenChannelDesc,
      title: title,
      body: body,
      fireAt: fireAt,
      payload: NotificationTapEvent(
        kind: NotificationTapKind.openQualityCheck,
        targetId: batchId,
      ),
      highPriorityAlarm: true,
      soundName: _ovenSound,
    );
  }

  @override
  Future<void> showOngoingOvenTimer({
    required String batchId,
    required String title,
    required String body,
    required DateTime endsAt,
    DateTime? startedAt,
    String? doneLabel,
    String? addMinutesLabel,
  }) async {
    final shownAsLiveActivity = await _datasource.showLiveActivity(
      key: batchId,
      title: title,
      subtitle: body,
      startedAt: startedAt ?? DateTime.now(),
      endsAt: endsAt,
      doneLabel: doneLabel ?? title,
    );
    // Con Live Activity visible, la notificación fija sería un duplicado.
    if (shownAsLiveActivity) return;
    await _datasource.showOngoingCountdown(
      id: _stableId('n1_live_$batchId'),
      channelId: NotificationsImplDt.ovenLiveChannelId,
      channelName: NotificationsImplDt.ovenLiveChannelName,
      channelDescription: NotificationsImplDt.ovenLiveChannelDesc,
      title: title,
      body: body,
      endsAt: endsAt,
      payload: NotificationTapEvent(
        kind: NotificationTapKind.openOvenTimer,
        targetId: batchId,
      ),
      addMinutesLabel: addMinutesLabel,
    );
  }

  @override
  Future<void> cancelOngoingOvenTimer(String batchId) async {
    await _datasource.endLiveActivity(batchId);
    await _datasource.cancel(_stableId('n1_live_$batchId'));
  }

  @override
  Future<void> showOvenFinishedNow({
    required String batchId,
    required String title,
    required String body,
  }) {
    return _datasource.showNow(
      id: _stableId('n1_done_$batchId'),
      channelId: NotificationsImplDt.ovenChannelId,
      channelName: NotificationsImplDt.ovenChannelName,
      channelDescription: NotificationsImplDt.ovenChannelDesc,
      title: title,
      body: body,
      payload: NotificationTapEvent(
        kind: NotificationTapKind.openQualityCheck,
        targetId: batchId,
      ),
      highPriority: true,
      soundName: _ovenSound,
    );
  }

  @override
  Future<void> cancelOvenTimer(String batchId) {
    return _datasource.cancel(_stableId('n1_oven_$batchId'));
  }

  @override
  Future<void> scheduleCollectionReminder({
    required String sellingPointId,
    required String title,
    required String body,
    required DateTime fireAt,
  }) {
    return _datasource.schedule(
      id: _stableId('n2_collect_$sellingPointId'),
      channelId: NotificationsImplDt.businessChannelId,
      channelName: NotificationsImplDt.businessChannelName,
      channelDescription: NotificationsImplDt.businessChannelDesc,
      title: title,
      body: body,
      fireAt: fireAt,
      payload: NotificationTapEvent(
        kind: NotificationTapKind.openSettlement,
        targetId: sellingPointId,
      ),
      highPriorityAlarm: false,
      soundName: _chimeSound,
    );
  }

  @override
  Future<void> cancelCollectionReminder(String sellingPointId) {
    return _datasource.cancel(_stableId('n2_collect_$sellingPointId'));
  }

  @override
  Future<void> scheduleAgingStockAlert({
    required String sellingPointId,
    required String title,
    required String body,
    required DateTime fireAt,
  }) {
    return _datasource.schedule(
      id: _stableId('n3_aging_$sellingPointId'),
      channelId: NotificationsImplDt.businessChannelId,
      channelName: NotificationsImplDt.businessChannelName,
      channelDescription: NotificationsImplDt.businessChannelDesc,
      title: title,
      body: body,
      fireAt: fireAt,
      payload: NotificationTapEvent(
        kind: NotificationTapKind.openPlaceDetail,
        targetId: sellingPointId,
      ),
      highPriorityAlarm: false,
      soundName: _chimeSound,
    );
  }

  @override
  Future<void> cancelAgingStockAlert(String sellingPointId) {
    return _datasource.cancel(_stableId('n3_aging_$sellingPointId'));
  }

  @override
  Future<void> showLowStockAlert({
    required String title,
    required String body,
  }) {
    return _datasource.showNow(
      id: _stableId('n4_low_stock'),
      channelId: NotificationsImplDt.pantryChannelId,
      channelName: NotificationsImplDt.pantryChannelName,
      channelDescription: NotificationsImplDt.pantryChannelDesc,
      title: title,
      body: body,
      payload: const NotificationTapEvent(
        kind: NotificationTapKind.openShoppingList,
      ),
      soundName: _pantrySound,
    );
  }

  @override
  Future<void> notifyLowStockItems({
    required List<String> supplyNames,
    required bool isEn,
  }) async {
    if (supplyNames.isEmpty) return;
    final lower = supplyNames.map((n) => n.toLowerCase()).toList();
    final String joined;
    if (lower.length == 1) {
      joined = lower.first;
    } else if (lower.length == 2) {
      joined = isEn
          ? '${lower[0]} and ${lower[1]}'
          : '${lower[0]} y ${lower[1]}';
    } else {
      final rest = lower.length - 2;
      joined = isEn
          ? '${lower.take(2).join(', ')} and $rest more'
          : '${lower.take(2).join(', ')} y $rest más';
    }
    await showLowStockAlert(
      title: isEn ? 'Running low on $joined' : 'Queda poco de $joined',
      body: isEn
          ? 'Tap to open your shopping list.'
          : 'Toca para ver tu lista para comprar.',
    );
    await playSound(BakerySound.pantryJar);
  }

  @override
  Future<void> playSound(BakerySound sound) {
    final assetPath = switch (sound) {
      BakerySound.ovenBell => AssetsHelper.soundOvenBell,
      BakerySound.bakeryChime => AssetsHelper.soundBakeryChime,
      BakerySound.pantryJar => AssetsHelper.soundPantryJar,
      BakerySound.ovenStart => AssetsHelper.soundOvenStart,
      BakerySound.timerPlus => AssetsHelper.soundTimerPlus,
      BakerySound.cashRegister => AssetsHelper.soundCashRegister,
      BakerySound.basketBought => AssetsHelper.soundBasketBought,
      BakerySound.batchSaved => AssetsHelper.soundBatchSaved,
      BakerySound.paperStamp => AssetsHelper.soundPaperStamp,
      BakerySound.lossSoftThud => AssetsHelper.soundLossSoftThud,
      BakerySound.doughPop => AssetsHelper.soundDoughPop,
      BakerySound.undoWhoosh => AssetsHelper.soundUndoWhoosh,
    };
    return _datasource.playSoundAsset(assetPath);
  }

  @override
  Future<void> cancelAll() => _datasource.cancelAll();

  @override
  void dispose() => _datasource.dispose();
}
