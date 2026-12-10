import 'dart:async';

import 'package:flutter/material.dart';
import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:recetas/domain/model/onboarding/models.dart';
import 'package:recetas/domain/model/settings/models.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/device/repositories.dart';
import 'package:recetas/domain/repository/onboarding/repositories.dart';
import 'package:recetas/domain/repository/settings/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:stacked/stacked.dart';

/// ViewModel raíz que escucha configuración, bienvenida, toques en notificaciones
/// y el monitor en vivo de etapas de horneado.
class AppViewModel extends BaseViewModel with NavigatorMixin {
  AppViewModel(
    this._settingsRepository,
    this._onboardingRepository,
    this._notificationsRepository,
    this._batchRepository,
  ) {
    _settingsSub = _settingsRepository.watch.listen((_) => notifyListeners());
    _onboardingSub = _onboardingRepository.watch.listen((_) {
      notifyListeners();
      unawaited(_syncActiveOvenMonitor());
    });
    _notifTapSub = _notificationsRepository.onTap.listen(_handleNotifTap);
    _batchSub = _batchRepository.watchChanges.listen(
      (_) => unawaited(_syncActiveOvenMonitor()),
    );
    unawaited(_syncActiveOvenMonitor());
    unawaited(_syncSystemPermissions());
  }

  final SettingsRepository _settingsRepository;
  final OnboardingRepository _onboardingRepository;
  final NotificationsRepository _notificationsRepository;
  final BatchRepository _batchRepository;

  StreamSubscription<AppSettings>? _settingsSub;
  StreamSubscription<OnboardingState>? _onboardingSub;
  StreamSubscription<NotificationTapEvent>? _notifTapSub;
  StreamSubscription<void>? _batchSub;
  Timer? _ovenTimer;
  bool _completingStage = false;
  bool _disposed = false;

  void _handleNotifTap(NotificationTapEvent event) {
    if (!hasCompletedWelcome) return;
    switch (event.kind) {
      case NotificationTapKind.openQualityCheck:
        if (event.targetId != null) {
          navigationService.navigateToQualityCheckView(
            batchId: event.targetId!,
          );
        }
      case NotificationTapKind.openOvenTimer:
        if (event.targetId != null) {
          navigationService.navigateToOvenTimerView(batchId: event.targetId!);
        }
      case NotificationTapKind.addOvenFiveMinutes:
        if (event.targetId != null) {
          unawaited(_addFiveMinutesFromNotification(event.targetId!));
        }
      case NotificationTapKind.openSettlement:
        navigationService.navigateToSettlementView(
          initialSellingPointId: event.targetId,
        );
      case NotificationTapKind.openPlaceDetail:
        if (event.targetId != null) {
          navigationService.navigateToPlaceDetailView(
            sellingPointId: event.targetId!,
          );
        }
      case NotificationTapKind.openShoppingList:
        navigationService.navigateToShoppingListView();
      case NotificationTapKind.openAlerts:
        navigationService.navigateToAlertsAdviceView();
    }
  }

  /// Sincroniza el estado real de permisos y reevalúa si el horno venció en segundo plano.
  Future<void> onAppResumed() async {
    await _syncSystemPermissions();
    await _syncActiveOvenMonitor();
  }

  Future<void> _syncSystemPermissions() async {
    try {
      final enabled = await _notificationsRepository.areNotificationsEnabled();
      if (_disposed) return;
      final current = _settingsRepository.current.notificationPermission;
      // Nunca promover `unasked` → granted: eso lo decide S04 en el primer uso.
      if (enabled && current == AppNotificationPermissionState.denied) {
        await _settingsRepository.setNotificationPermission(
          AppNotificationPermissionState.granted,
        );
      } else if (!enabled &&
          current == AppNotificationPermissionState.granted) {
        await _settingsRepository.setNotificationPermission(
          AppNotificationPermissionState.denied,
        );
      }
    } catch (_) {
      // Silencio seguro si el plugin nativo no está disponible en pruebas.
    }
  }

  Future<void> _syncActiveOvenMonitor() async {
    _ovenTimer?.cancel();
    _ovenTimer = null;
    if (_disposed || !hasCompletedWelcome) return;
    try {
      var active = await _batchRepository.getActiveOvenBatch();
      if (_disposed || active == null) return;
      // En pausa no hay fin que vigilar; al reanudar se vuelve a sincronizar.
      if (active.isPaused) return;

      // Si acabamos de meter al horno y el fin quedó en 0, reparar antes de completar.
      final startedAt = active.stageStartedAt;
      final justStarted =
          startedAt != null &&
          DateTime.now().difference(startedAt) < const Duration(seconds: 5);
      if (justStarted) {
        final healed = await _batchRepository.healStageEndsAtIfNeeded(
          active.id,
        );
        if (healed != null) active = healed;
      }
      if (_disposed || active.stageEndsAt == null) return;

      final remaining = active.stageEndsAt!.difference(DateTime.now());
      final batchId = active.id;
      if (remaining <= Duration.zero) {
        if (justStarted) {
          final mins = (active.currentStage?.minutes ?? 1).clamp(1, 240);
          _ovenTimer = Timer(Duration(minutes: mins), () {
            unawaited(_completeOvenStageById(batchId));
          });
          return;
        }
        await _completeOvenStage(active);
        return;
      }
      _ovenTimer = Timer(remaining, () {
        unawaited(_completeOvenStageById(batchId));
      });
    } catch (_) {
      // Evita fallos si la base se reinicia durante pruebas.
    }
  }

  /// Alarma de fin de etapa + horno en marcha (Live Activity o notificación fija).
  Future<void> _publishOvenInProgress(Batch batch) async {
    final ends = batch.stageEndsAt;
    if (ends == null || batch.isPaused) return;
    final isEn = _settingsRepository.current.languageCode == 'en';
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

  /// Botón «+5 min» de la notificación fija: suma, reprograma y abre S24.
  Future<void> _addFiveMinutesFromNotification(String batchId) async {
    try {
      final updated = await _batchRepository.addMinutesToCurrentStage(
        batchId,
        5,
      );
      if (_disposed || updated == null) return;
      if (updated.status == BatchStatus.baking) {
        await _notificationsRepository.playSound(BakerySound.timerPlus);
        if (_settingsRepository.current.notificationPermission ==
            AppNotificationPermissionState.granted) {
          await _publishOvenInProgress(updated);
        }
        await _syncActiveOvenMonitor();
      }
      await navigationService.navigateToOvenTimerView(batchId: batchId);
    } catch (_) {
      // Silencio seguro si la tanda ya no existe.
    }
  }

  Future<void> _completeOvenStageById(String batchId) async {
    final latest = await _batchRepository.getBatchById(batchId);
    if (latest == null || latest.status != BatchStatus.baking) return;
    await _completeOvenStage(latest);
  }

  Future<void> _completeOvenStage(Batch batch) async {
    if (_disposed || _completingStage) return;
    _completingStage = true;
    try {
      final updated = await _batchRepository.completeCurrentStage(
        batch.id,
        force: false,
      );
      if (_disposed || updated == null) return;
      // Si el repo rechazó el cierre (aún no vencía), reprogramar monitor.
      if (updated.status == BatchStatus.baking &&
          updated.currentStageIndex == batch.currentStageIndex &&
          (updated.isPaused ||
              (updated.stageEndsAt != null &&
                  updated.stageEndsAt!.isAfter(DateTime.now())))) {
        _completingStage = false;
        await _syncActiveOvenMonitor();
        return;
      }
      final isEn = _settingsRepository.current.languageCode == 'en';
      final granted =
          _settingsRepository.current.notificationPermission ==
          AppNotificationPermissionState.granted;

      if (updated.status == BatchStatus.baking && updated.stageEndsAt != null) {
        if (granted) await _publishOvenInProgress(updated);
      } else {
        await _notificationsRepository.cancelOngoingOvenTimer(updated.id);
        await _notificationsRepository.playSound(BakerySound.ovenBell);
        if (granted) {
          await _notificationsRepository.showOvenFinishedNow(
            batchId: updated.id,
            title: isEn
                ? '${updated.shortLabel} ready!'
                : '¡Listo ${updated.shortLabel}!',
            body: isEn
                ? 'Baking finished. Tap to count how many came out.'
                : 'Terminó el horneado. Toca para revisar cuántas salieron.',
          );
        }
      }
    } catch (_) {
      // Silencio seguro si el ciclo termina durante cierre o test.
    } finally {
      _completingStage = false;
    }
  }

  bool get hasCompletedWelcome =>
      _onboardingRepository.current.hasCompletedWelcome;

  ThemeMode get themeMode =>
      _settingsRepository.current.themePreference.toThemeMode();

  Locale? get locale => _settingsRepository.current.toLocale();

  /// Si el teléfono está en inglés usa inglés; cualquier otro idioma cae en español.
  Locale resolveLocale(
    Locale? deviceLocale,
    Iterable<Locale> supportedLocales,
  ) {
    if (deviceLocale != null &&
        deviceLocale.languageCode.toLowerCase() == 'en') {
      return const Locale('en');
    }
    return const Locale('es');
  }

  @override
  void dispose() {
    _disposed = true;
    _ovenTimer?.cancel();
    _settingsSub?.cancel();
    _onboardingSub?.cancel();
    _notifTapSub?.cancel();
    _batchSub?.cancel();
    super.dispose();
  }
}
