import 'dart:async';

import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:recetas/domain/model/settings/models.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/device/repositories.dart';
import 'package:recetas/domain/repository/settings/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

/// ViewModel de S24 "Temporizador" del horno con avance automático entre etapas.
class OvenTimerViewModel extends BaseViewModel with NavigatorMixin {
  OvenTimerViewModel(
    this._batchRepository,
    this._notificationsRepository,
    this._settingsRepository,
  );

  // Intervalo de refresco visual del reloj cada 1 s (no es animación).
  static const Duration _tickInterval = Duration(seconds: 1);
  // Evita completar la tanda al abrir S24 si el fin quedó en 0 por un desfase.
  static const Duration _startGrace = Duration(seconds: 5);

  final BatchRepository _batchRepository;
  final NotificationsRepository _notificationsRepository;
  final SettingsRepository _settingsRepository;

  Batch? _batch;
  Duration _remaining = Duration.zero;
  Timer? _ticker;
  bool _advancing = false;

  /// Sube al sumar minutos: el anillo anima perilla + CountUp.
  int _motionNonce = 0;
  int? _lastAddedMinutes;
  Duration? _animateFromRemaining;
  double? _animateFromProgress;

  Batch? get batch => _batch;
  Duration get remaining => _remaining;
  bool get isFinished => _batch?.status != BatchStatus.baking;
  bool get isPaused => _batch?.isPaused ?? false;
  int get motionNonce => _motionNonce;
  int? get lastAddedMinutes => _lastAddedMinutes;
  Duration? get animateFromRemaining => _animateFromRemaining;
  double? get animateFromProgress => _animateFromProgress;

  double get progress {
    final b = _batch;
    if (b == null) return 0;
    final totalSecs = (b.currentStage?.minutes ?? 1).clamp(1, 240) * 60;
    if (totalSecs <= 0) return 1.0;
    return (1.0 - (_remaining.inSeconds / totalSecs)).clamp(0.0, 1.0);
  }

  StreamSubscription<void>? _changesSub;

  /// Cambios hechos fuera de S24 (p. ej. «+5 min» desde la notificación).
  Future<void> _reloadFromRepository() async {
    final b = _batch;
    if (b == null || _advancing) return;
    final latest = await _batchRepository.getBatchById(b.id);
    if (latest == null) return;
    final unchanged =
        latest.stageEndsAt == _batch?.stageEndsAt &&
        latest.stagePausedAt == _batch?.stagePausedAt &&
        latest.status == _batch?.status;
    if (unchanged) return;
    _batch = latest;
    _syncRemaining();
    _ensureTicker();
    notifyListeners();
  }

  Future<void> init(String batchId) async {
    _changesSub ??= _batchRepository.watchChanges.listen(
      (_) => unawaited(_reloadFromRepository()),
    );
    // Si al meter al horno el fin quedó en el pasado, lo reparamos antes del UI.
    final healed = await _batchRepository.healStageEndsAtIfNeeded(batchId);
    _batch =
        healed ?? await runBusyFuture(_batchRepository.getBatchById(batchId));
    _syncRemaining();
    _recoverLocalRemainingIfNeeded();
    _ensureTicker();
    notifyListeners();
  }

  void _syncRemaining() {
    final b = _batch;
    if (b == null || b.status != BatchStatus.baking || b.stageEndsAt == null) {
      _remaining = Duration.zero;
      return;
    }
    _remaining = b.stageRemaining(DateTime.now()) ?? Duration.zero;
  }

  /// Fallback visual si remaining sigue en 0 tras heal (no completa la tanda).
  void _recoverLocalRemainingIfNeeded() {
    final b = _batch;
    if (b == null || b.status != BatchStatus.baking) return;
    if (_remaining > Duration.zero) return;

    final startedAt = b.stageStartedAt;
    final justStarted =
        startedAt != null && DateTime.now().difference(startedAt) < _startGrace;
    if (!justStarted) return;

    final mins = (b.currentStage?.minutes ?? 1).clamp(1, 240);
    _remaining = Duration(minutes: mins);
  }

  void _ensureTicker() {
    _ticker?.cancel();
    if (_batch == null || _batch!.status != BatchStatus.baking) return;
    if (_batch!.isPaused) return;

    if (_remaining <= Duration.zero) {
      final startedAt = _batch!.stageStartedAt;
      final justStarted =
          startedAt != null &&
          DateTime.now().difference(startedAt) < _startGrace;
      if (justStarted) {
        _recoverLocalRemainingIfNeeded();
      } else {
        unawaited(_advanceStage(force: false));
        return;
      }
    }

    _ticker = Timer.periodic(_tickInterval, (_) {
      _syncRemaining();
      notifyListeners();
      if (_remaining <= Duration.zero) {
        _ticker?.cancel();
        unawaited(_advanceStage(force: false));
      }
    });
  }

  Future<void> _advanceStage({required bool force}) async {
    final b = _batch;
    if (b == null || _advancing) return;
    if (b.status != BatchStatus.baking) return;
    _advancing = true;
    try {
      final updated = await _batchRepository.completeCurrentStage(
        b.id,
        force: force,
      );
      if (updated == null) return;
      _batch = updated;
      // Solo campana / cancelar aviso cuando realmente dejó de hornear.
      if (_batch!.status != BatchStatus.baking) {
        await _syncOvenNotification(_batch);
      } else if (force ||
          _batch!.id != b.id ||
          _batch!.currentStageIndex != b.currentStageIndex) {
        await _syncOvenNotification(_batch);
      }
      _syncRemaining();
      _ensureTicker();
      notifyListeners();
    } finally {
      _advancing = false;
    }
  }

  Future<void> addMinutes(int minutes) async {
    final b = _batch;
    if (b == null) return;
    final fromRemaining = _remaining;
    final fromProgress = progress;
    _batch = await _batchRepository.addMinutesToCurrentStage(b.id, minutes);
    await _notificationsRepository.playSound(BakerySound.timerPlus);
    await _syncOvenNotification(_batch);
    _syncRemaining();
    _ensureTicker();
    _animateFromRemaining = fromRemaining;
    _animateFromProgress = fromProgress;
    _lastAddedMinutes = minutes;
    _motionNonce++;
    notifyListeners();
  }

  /// Cancela la tanda en horno (repone el almacén) y quita sus avisos.
  Future<bool> cancelBatch() async {
    final b = _batch;
    if (b == null || b.status != BatchStatus.baking || _advancing) return false;
    _advancing = true;
    try {
      _ticker?.cancel();
      final cancelled = await _batchRepository.cancelBakingBatch(b.id);
      if (!cancelled) {
        _ensureTicker();
        return false;
      }
      await _notificationsRepository.cancelOvenTimer(b.id);
      await _notificationsRepository.cancelOngoingOvenTimer(b.id);
      return true;
    } finally {
      _advancing = false;
    }
  }

  /// Pausa o reanuda el tiempo de cocción; en pausa no queda ningún aviso armado.
  Future<void> togglePause() async {
    final b = _batch;
    if (b == null || b.status != BatchStatus.baking || _advancing) return;
    final updated = b.isPaused
        ? await _batchRepository.resumeCurrentStage(b.id)
        : await _batchRepository.pauseCurrentStage(b.id);
    if (updated == null) return;
    _batch = updated;
    await _syncOvenNotification(updated);
    _syncRemaining();
    _ensureTicker();
    notifyListeners();
  }

  Future<void> _syncOvenNotification(Batch? batch) async {
    if (batch == null) return;
    if (batch.isPaused) {
      await _notificationsRepository.cancelOvenTimer(batch.id);
      await _notificationsRepository.cancelOngoingOvenTimer(batch.id);
      return;
    }
    if (batch.status != BatchStatus.baking || batch.stageEndsAt == null) {
      await _notificationsRepository.cancelOvenTimer(batch.id);
      await _notificationsRepository.cancelOngoingOvenTimer(batch.id);
      await _notificationsRepository.playSound(BakerySound.ovenBell);
      return;
    }
    if (_settingsRepository.current.notificationPermission !=
        AppNotificationPermissionState.granted) {
      return;
    }
    final isEn = _settingsRepository.current.languageCode == 'en';
    final ends = batch.stageEndsAt!;
    final stageName = batch.currentStage?.name ?? (isEn ? 'Bake' : 'Horno');
    final hh = ends.hour.toString().padLeft(2, '0');
    final mm = ends.minute.toString().padLeft(2, '0');
    await _notificationsRepository.scheduleOvenTimer(
      batchId: batch.id,
      title: isEn
          ? 'Oven ready · ${batch.shortLabel}'
          : 'Listo el horno · ${batch.shortLabel}',
      body: isEn
          ? 'Stage «$stageName» finished. Tap to check your batch.'
          : 'Terminó la etapa «$stageName». Toca para revisar tu tanda.',
      fireAt: ends,
    );
    await _notificationsRepository.showOngoingOvenTimer(
      batchId: batch.id,
      title: isEn
          ? 'In the oven · ${batch.shortLabel}'
          : 'En el horno · ${batch.shortLabel}',
      body: isEn
          ? 'Stage «$stageName» · ready at $hh:$mm'
          : 'Etapa «$stageName» · listo a las $hh:$mm',
      endsAt: ends,
      startedAt: batch.stageStartedAt,
      doneLabel: isEn
          ? '${batch.shortLabel} ready!'
          : '¡Listo ${batch.shortLabel}!',
      addMinutesLabel: '+5 min',
    );
  }

  Future<void> finishStageNow() => _advanceStage(force: true);

  /// Cierra S24 hacia abajo; si no hay nada debajo, entra al Shell (Inicio).
  void minimize() {
    final canPop = StackedService.navigatorKey?.currentState?.canPop() ?? false;
    if (canPop) {
      navigationService.back();
    } else {
      navigationService.clearStackAndShow(Routes.shellView);
    }
  }

  Future<void> openLogChange() async {
    final b = _batch;
    if (b == null) return;
    await navigationService.navigateToBatchEventsView(batchId: b.id);
    _batch = await _batchRepository.getBatchById(b.id);
    _syncRemaining();
    _ensureTicker();
    notifyListeners();
  }

  Future<void> goToQualityCheck() async {
    final b = _batch;
    if (b == null) return;
    await navigationService.replaceWithQualityCheckView(batchId: b.id);
  }

  @override
  void dispose() {
    unawaited(_changesSub?.cancel());
    _ticker?.cancel();
    super.dispose();
  }
}
