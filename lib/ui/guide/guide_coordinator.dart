import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:recetas/app/app.router.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/onboarding/repositories.dart';
import 'package:recetas/ui/guide/guide_catalog.dart';
import 'package:recetas/ui/guide/guide_script.dart';
import 'package:recetas/ui/guide/guide_shell_bridge.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:stacked_services/stacked_services.dart';

/// Origen del tour activo (afecta complete / skip).
enum GuideTourOrigin { onboarding, hub }

/// Elección al saltar el tour de onboarding.
enum _GuideSkipChoice { clean, keep }

/// Orquesta tours multi-pantalla (segmentos) y la cadena de onboarding.
class GuideCoordinator {
  GuideCoordinator(
    this._navigationService,
    this._onboardingRepository,
    this._catalogRepository,
    this._shellBridge,
  ) {
    ensureRegistered();
  }

  final NavigationService _navigationService;
  final OnboardingRepository _onboardingRepository;
  final CatalogRepository _catalogRepository;
  final GuideShellBridge _shellBridge;

  late final GuideNavContext _navCtx = GuideNavContext(
    navigation: _navigationService,
    shell: _shellBridge,
    catalog: _catalogRepository,
  );

  /// Visible mientras se navega / espera targets de un segmento.
  final ValueNotifier<bool> isWaitingForScreen = ValueNotifier(false);

  ShowcaseView? _showcase;
  GuideTourOrigin? _origin;
  GuideFlow? _activeFlow;
  bool _handlingExit = false;
  bool _suppressDismissHandler = false;

  List<GuideSegment> _segments = const [];
  int _segmentIndex = 0;
  bool _pendingSegment = false;
  bool _startingSegment = false;
  String? _pendingSegmentId;

  int? _onboardingIndex;

  /// Pasos reales mostrados en el showcase actual (evita onFinish vacío → salto de flujo).
  int _stepsShown = 0;
  bool _showcaseLive = false;

  /// Tras S04+Shell: Home con demo debe disparar el tour (no el await de Welcome).
  bool _waitingForHomeKickoff = false;

  /// Sample cargado solo para este tour del hub → al terminar se limpia.
  bool _hubOwnsSample = false;

  /// Hay un tour (onboarding o hub) en curso.
  bool get isTourActive => _origin != null || _waitingForHomeKickoff;

  /// Overlay de espera solo con sesión de guía viva (evita huérfanos en S01).
  bool get shouldShowTourLoading => isWaitingForScreen.value && isTourActive;

  /// Apaga el overlay aunque el tour ya no exista (Saltar huérfano).
  void dismissTourLoadingOverlay() => _setWaiting(false);

  void ensureRegistered() {
    if (_showcase != null) return;
    _showcase = ShowcaseView.register(
      scope: 'recetas',
      enableAutoScroll: true,
      // Solo pasamos keys ya montados; si falta alguno no quemamos el tour.
      skipIfTargetNotPresent: true,
      disableBarrierInteraction: true,
      overlayColor: AppPalette.light.outline,
      overlayOpacity: 0.55,
      onStart: (index, key) {
        _stepsShown += 1;
        _showcaseLive = true;
      },
      onFinish: () {
        // Reentrada tras un finish real (showcase a veces dispara 2×): ignorar.
        if (_handlingExit) {
          _showcaseLive = false;
          _stepsShown = 0;
          return;
        }
        // Si no hubo ningún highlight, fue un skip-all: reintentar, no avanzar.
        if (!_showcaseLive || _stepsShown == 0) {
          developer.log(
            'Guía: onFinish vacío — reintento del segmento',
            name: 'GuideCoordinator',
          );
          _showcaseLive = false;
          _stepsShown = 0;
          if (_origin != null && _activeFlow != null && _segments.isNotEmpty) {
            _pendingSegment = true;
            _pendingSegmentId = _segments[_segmentIndex].id;
            _setWaiting(true);
            unawaited(
              Future<void>.delayed(const Duration(milliseconds: 400), () {
                // El tour pudo cerrarse mientras esperábamos.
                if (_handlingExit || _origin == null || !_pendingSegment) {
                  _setWaiting(false);
                  return;
                }
                unawaited(_tryStartPendingSegment());
              }),
            );
          }
          return;
        }
        _showcaseLive = false;
        _stepsShown = 0;
        // Bloquea onFinish/onDismiss reentrantes antes del microtask.
        _handlingExit = true;
        unawaited(_onSegmentFinished());
      },
      onDismiss: (_) {
        if (_suppressDismissHandler || _handlingExit) return;
        _showcaseLive = false;
        _stepsShown = 0;
        unawaited(_handleUserAbort());
      },
    );
  }

  Future<void> startOnboardingTour() async {
    ensureRegistered();
    developer.log('Guía: startOnboardingTour', name: 'GuideCoordinator');
    // Flag ANTES del seed: el emit de onboarding puede montar Shell/Home
    // en el mismo turno y notificar antes de volver de startWithSampleData.
    _onboardingIndex = 0;
    _waitingForHomeKickoff = true;

    await _onboardingRepository.startWithSampleData();

    // S04 sin overlay de espera: el usuario debe poder tocar Activar/Saltar.
    await _navigationService.navigateToNotificationPermissionView(
      autoContinue: true,
    );

    await _navigationService.clearStackAndShow(Routes.shellView);
    developer.log(
      'Guía: Shell listo — arrancando home',
      name: 'GuideCoordinator',
    );

    // Overlay solo ahora, mientras montan los targets de Inicio.
    _setWaiting(true);

    // No depender solo del load de Home: dos frames + kickoff directo.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        onHomeReadyForOnboardingTour();
      });
    });

    // Red de seguridad si el paint se demora.
    unawaited(
      Future<void>.delayed(const Duration(seconds: 3), () {
        if (_waitingForHomeKickoff) {
          developer.log(
            'Guía: fallback kickoff sin notify de Home',
            name: 'GuideCoordinator',
          );
          onHomeReadyForOnboardingTour();
        }
      }),
    );
    // No await del tour aquí: Welcome se destruye al hacer clearStack.
  }

  /// Home con demo montado (o Shell listo) → cadena desde Inicio.
  void onHomeReadyForOnboardingTour() {
    if (!_waitingForHomeKickoff) {
      // Tour ya en curso: reintenta montar el segmento home.
      onSegmentReady('home');
      return;
    }
    _waitingForHomeKickoff = false;
    developer.log(
      'Guía: Home listo → startFlow home',
      name: 'GuideCoordinator',
    );
    unawaited(
      _startFlow(
        GuideCatalog.onboardingChain.first,
        origin: GuideTourOrigin.onboarding,
      ),
    );
  }

  Future<void> startFlowFromHub({
    required GuideFlow flow,
    required bool loadSampleIfNeeded,
  }) async {
    ensureRegistered();
    _hubOwnsSample = false;
    if (loadSampleIfNeeded &&
        !_onboardingRepository.current.isSampleDataActive) {
      final hasRealData = await _onboardingRepository.hasUserBusinessData();
      if (!hasRealData) {
        await _onboardingRepository.startWithSampleData();
        _hubOwnsSample = true;
      }
    }
    _onboardingIndex = null;
    await _startFlow(flow, origin: GuideTourOrigin.hub);
  }

  Future<void> startHomeTourFromHub({required bool loadSampleIfNeeded}) =>
      startFlowFromHub(
        flow: GuideFlow.home,
        loadSampleIfNeeded: loadSampleIfNeeded,
      );

  /// Cancela el tour activo (overlay o tooltip «Saltar»).
  Future<void> skipActiveTour() async {
    if (_handlingExit) return;

    // Baja el overlay siempre: puede quedar huérfano al cerrar la cadena.
    _waitingForHomeKickoff = false;
    _pendingSegment = false;
    _pendingSegmentId = null;
    _setWaiting(false);

    if (_origin == null && _activeFlow == null) {
      return;
    }

    final showcase = _showcase;
    if (showcase != null && showcase.isShowcaseRunning) {
      _suppressDismissHandler = true;
      showcase.dismiss();
      await Future<void>.delayed(const Duration(milliseconds: 80));
      _suppressDismissHandler = false;
    }
    await _handleUserAbort();
  }

  /// Pantalla lista: el segmento pendiente puede arrancar.
  void onSegmentReady(String segmentId) {
    if (!_pendingSegment || _pendingSegmentId != segmentId) return;
    unawaited(_tryStartPendingSegment());
  }

  void onFlowContentReady(GuideFlow flow) {
    if (_activeFlow != flow || _segments.isEmpty) return;
    final id = _segments[_segmentIndex.clamp(0, _segments.length - 1)].id;
    onSegmentReady(id);
  }

  Future<void> _startFlow(
    GuideFlow flow, {
    required GuideTourOrigin origin,
  }) async {
    developer.log('Guía: startFlow $flow', name: 'GuideCoordinator');
    _origin = origin;
    _activeFlow = flow;
    _segments = GuideScript.segmentsFor(flow);
    _segmentIndex = 0;
    if (_segments.isEmpty) {
      await _onFlowFinished();
      return;
    }
    await _runCurrentSegment();
  }

  Future<void> _runCurrentSegment() async {
    if (_segmentIndex < 0 || _segmentIndex >= _segments.length) {
      await _onFlowFinished();
      return;
    }
    final segment = _segments[_segmentIndex];
    developer.log(
      'Guía: segmento ${segment.id} (${_segmentIndex + 1}/${_segments.length})',
      name: 'GuideCoordinator',
    );
    _setWaiting(true);
    _pendingSegment = true;
    _pendingSegmentId = segment.id;

    if (segment.prepare != null) {
      await segment.prepare!(_navCtx);
    }

    await _settleUi(const Duration(milliseconds: 200));
    await _tryStartPendingSegment();
  }

  Future<void> _tryStartPendingSegment() async {
    if (!_pendingSegment || _startingSegment) return;
    final segmentId = _pendingSegmentId;
    if (segmentId == null) return;
    if (_segmentIndex >= _segments.length) return;
    final segment = _segments[_segmentIndex];
    if (segment.id != segmentId) return;

    _startingSegment = true;
    _setWaiting(true);
    try {
      final readyKeys = await _waitForRenderableKeys(
        segment.keys,
        stillPending: () => _pendingSegment && _pendingSegmentId == segmentId,
      );
      if (!_pendingSegment || _pendingSegmentId != segmentId) {
        // Tour cancelado o flujo cerrado mientras esperábamos keys.
        if (_origin == null && _activeFlow == null) {
          _setWaiting(false);
        }
        return;
      }

      if (readyKeys.isEmpty) {
        // Home aún sin dashboard: dejamos pending + overlay; notify reintenta.
        developer.log(
          'Guía: sin targets aún para ${segment.id} — esperando notify',
          name: 'GuideCoordinator',
        );
        return;
      }

      _setWaiting(false);
      await _settleUi(const Duration(milliseconds: 250));

      if (!_pendingSegment || _pendingSegmentId != segmentId) {
        if (_origin == null && _activeFlow == null) {
          _setWaiting(false);
        }
        return;
      }

      // Re-filtra por si el settle desmontó algo.
      final showcase = _showcase;
      final present = showcase == null
          ? readyKeys
          : readyKeys.where(showcase.isTargetRendered).toList();
      if (present.isEmpty) {
        _setWaiting(true);
        return;
      }

      final started = await _startShowcase(present);
      if (!started) {
        _setWaiting(true);
        developer.log(
          'Guía: start falló para ${segment.id} — reintento con notify',
          name: 'GuideCoordinator',
        );
        return;
      }

      _pendingSegment = false;
      _pendingSegmentId = null;
    } finally {
      _startingSegment = false;
      if (_origin == null &&
          _activeFlow == null &&
          !_pendingSegment &&
          !_waitingForHomeKickoff) {
        _setWaiting(false);
      }
    }
  }

  Future<bool> _startShowcase(List<GlobalKey> keys) async {
    ensureRegistered();
    final showcase = _showcase;
    if (showcase == null || !showcase.enableShowcase) return false;
    if (keys.isEmpty) return false;

    if (showcase.isShowcaseRunning) {
      _suppressDismissHandler = true;
      showcase.dismiss();
      await Future<void>.delayed(const Duration(milliseconds: 120));
      _suppressDismissHandler = false;
    }

    _handlingExit = false;
    _stepsShown = 0;
    _showcaseLive = false;

    developer.log(
      'Guía: startShowCase present=${keys.length}',
      name: 'GuideCoordinator',
    );

    showcase.startShowCase(keys);
    // Dale tiempo a onStart del primer target.
    await SchedulerBinding.instance.endOfFrame;
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await SchedulerBinding.instance.endOfFrame;

    final ok = _showcaseLive || showcase.isShowcaseRunning || _stepsShown > 0;
    developer.log(
      'Guía: start result live=$_showcaseLive steps=$_stepsShown running=${showcase.isShowcaseRunning}',
      name: 'GuideCoordinator',
    );
    return ok;
  }

  /// Espera keys montados. Exige el primero del segmento (Home = ganancia).
  Future<List<GlobalKey>> _waitForRenderableKeys(
    List<GlobalKey> keys, {
    required bool Function() stillPending,
  }) async {
    final showcase = _showcase;
    if (showcase == null || keys.isEmpty) return const [];

    final deadline = DateTime.now().add(const Duration(seconds: 15));
    while (stillPending() && DateTime.now().isBefore(deadline)) {
      // El primer key del guion debe existir (en Home: Ganancia real).
      if (!showcase.isTargetRendered(keys.first)) {
        await Future<void>.delayed(const Duration(milliseconds: 80));
        continue;
      }

      // Primer target listo: espera al resto del dashboard.
      final restDeadline = DateTime.now().add(
        const Duration(milliseconds: 1200),
      );
      while (stillPending() && DateTime.now().isBefore(restDeadline)) {
        final present = keys.where(showcase.isTargetRendered).toList();
        if (present.length >= keys.length) {
          await _settleUi(const Duration(milliseconds: 150));
          return present;
        }
        await Future<void>.delayed(const Duration(milliseconds: 80));
      }

      final finalKeys = keys.where(showcase.isTargetRendered).toList();
      if (finalKeys.isNotEmpty && showcase.isTargetRendered(keys.first)) {
        await _settleUi(const Duration(milliseconds: 150));
        return finalKeys;
      }
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }

    final last = keys.where(showcase.isTargetRendered).toList();
    if (last.isNotEmpty && showcase.isTargetRendered(keys.first)) {
      return last;
    }
    return const [];
  }

  Future<void> _settleUi(Duration delay) async {
    await SchedulerBinding.instance.endOfFrame;
    await Future<void>.delayed(delay);
    await SchedulerBinding.instance.endOfFrame;
  }

  /// [onFinish] ya puso `_handlingExit = true` de forma síncrona.
  Future<void> _onSegmentFinished() async {
    final next = _segmentIndex + 1;
    if (next < _segments.length) {
      _segmentIndex = next;
      _handlingExit = false;
      await Future<void>.delayed(const Duration(milliseconds: 200));
      await _runCurrentSegment();
      return;
    }
    // Sigue bloqueado hasta que _onFlowFinished tome el control.
    await _onFlowFinished(alreadyLocked: true);
  }

  Future<void> _onFlowFinished({bool alreadyLocked = false}) async {
    if (!alreadyLocked) {
      if (_handlingExit) return;
      _handlingExit = true;
    }
    final origin = _origin;
    final finishedIndex = _onboardingIndex;
    _origin = null;
    _activeFlow = null;
    _segments = const [];
    _segmentIndex = 0;
    _pendingSegment = false;
    _pendingSegmentId = null;
    _waitingForHomeKickoff = false;

    _navigationService.popUntil((route) {
      return route.settings.name == Routes.shellView || route.isFirst;
    });

    if (origin == GuideTourOrigin.onboarding) {
      final nextIndex = (finishedIndex ?? 0) + 1;
      if (nextIndex < GuideCatalog.onboardingChain.length) {
        _onboardingIndex = nextIndex;
        _setWaiting(true);
        _handlingExit = false;
        await Future<void>.delayed(const Duration(milliseconds: 280));
        await _startFlow(
          GuideCatalog.onboardingChain[nextIndex],
          origin: GuideTourOrigin.onboarding,
        );
        return;
      }
      // Cadena completa → S01. Overlay OFF antes de cualquier await.
      _onboardingIndex = null;
      _setWaiting(false);
      developer.log(
        'Guía: cadena completa → Welcome afterGuide',
        name: 'GuideCoordinator',
      );
      try {
        _suppressDismissHandler = true;
        final showcase = _showcase;
        if (showcase != null && showcase.isShowcaseRunning) {
          showcase.dismiss();
        }
        await _onboardingRepository.clearSampleData();
        await _navigationService.clearStackAndShow(
          Routes.welcomeView,
          arguments: const WelcomeViewArguments(afterGuide: true),
        );
      } finally {
        _suppressDismissHandler = false;
        _setWaiting(false);
        _handlingExit = false;
      }
      return;
    }

    if (origin == GuideTourOrigin.hub) {
      _hubOwnsSample = false;
      if (_onboardingRepository.current.isSampleDataActive) {
        await _onboardingRepository.clearSampleData();
        developer.log(
          'Guía: hub terminó — sample temporal limpiado',
          name: 'GuideCoordinator',
        );
      }
    }

    _shellBridge.requestTab(0);
    _setWaiting(false);
    _handlingExit = false;
  }

  /// Desde S01 (afterGuide): asegura limpio e entra al Shell vacío.
  Future<void> finishOnboardingWelcome() async {
    _waitingForHomeKickoff = false;
    _hubOwnsSample = false;
    _onboardingIndex = null;
    _origin = null;
    _activeFlow = null;
    _segments = const [];
    _segmentIndex = 0;
    _pendingSegment = false;
    _pendingSegmentId = null;
    _setWaiting(false);

    if (_onboardingRepository.current.isSampleDataActive) {
      await _onboardingRepository.clearSampleData();
    }
    await _navigationService.clearStackAndShow(Routes.shellView);
    _shellBridge.requestTab(0);
    _handlingExit = false;
  }

  Future<void> _handleUserAbort() async {
    if (_handlingExit) return;
    _handlingExit = true;
    final origin = _origin;
    final wasWaitingKickoff = _waitingForHomeKickoff;
    _origin = null;
    _activeFlow = null;
    _segments = const [];
    _segmentIndex = 0;
    _pendingSegment = false;
    _pendingSegmentId = null;
    _waitingForHomeKickoff = false;
    _setWaiting(false);
    final wasOnboarding =
        origin == GuideTourOrigin.onboarding || wasWaitingKickoff;
    final clearHubSample = origin == GuideTourOrigin.hub && _hubOwnsSample;
    _hubOwnsSample = false;
    _onboardingIndex = null;

    if (wasOnboarding) {
      if (await _onboardingRepository.hasPendingUserDataBackup()) {
        await _onboardingRepository.clearSampleData();
      } else {
        final choice = await _askSkipChoice();
        if (choice == _GuideSkipChoice.clean) {
          await _onboardingRepository.clearSampleData();
        }
      }
    } else if (clearHubSample) {
      await _onboardingRepository.clearSampleData();
    }

    _navigationService.popUntil((route) {
      return route.settings.name == Routes.shellView || route.isFirst;
    });
    _shellBridge.requestTab(0);
    _handlingExit = false;
  }

  Future<_GuideSkipChoice> _askSkipChoice() async {
    final ctx = StackedService.navigatorKey?.currentContext;
    if (ctx == null || !ctx.mounted) return _GuideSkipChoice.clean;

    final animations = ctx.animations;
    final result = await showModalBottomSheet<_GuideSkipChoice>(
      context: ctx,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: ctx.tokens.scrim,
      sheetAnimationStyle: AnimationStyle(
        duration: animations.sheetIn,
        reverseDuration: animations.sheetOut,
      ),
      builder: (sheetContext) {
        final colors = sheetContext.colors;
        final tokens = sheetContext.tokens;
        final sheetL10n = sheetContext.l10n;

        return Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppRadius.sheetBorder,
            border: Border(
              top: BorderSide(color: colors.outline, width: tokens.borderWidth),
              left: BorderSide(
                color: colors.outline,
                width: tokens.borderWidth,
              ),
              right: BorderSide(
                color: colors.outline,
                width: tokens.borderWidth,
              ),
            ),
          ),
          padding: EdgeInsets.fromLTRB(
            18,
            10,
            18,
            MediaQuery.paddingOf(sheetContext).bottom + 18,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    borderRadius: AppRadius.pillBorder,
                  ),
                ),
              ),
              verticalSpaceM,
              Text(
                sheetL10n.guideSkipConfirmTitle,
                style: AppTextStyles.style(
                  size: 22,
                  weight: FontWeight.w800,
                  height: 1.2,
                  color: colors.onSurface,
                ),
              ),
              verticalSpaceS,
              Text(
                sheetL10n.guideSkipConfirmBody,
                style: AppTextStyles.style(
                  size: 15,
                  weight: FontWeight.w400,
                  height: 1.45,
                  color: colors.onSurfaceVariant,
                ),
              ),
              verticalSpaceXl,
              AppButton.primary(
                label: sheetL10n.guideSkipConfirmClean,
                expanded: true,
                onPressed: () =>
                    Navigator.of(sheetContext).pop(_GuideSkipChoice.clean),
              ),
              verticalSpaceS,
              AppButton.secondary(
                label: sheetL10n.guideSkipConfirmKeepSample,
                expanded: true,
                onPressed: () =>
                    Navigator.of(sheetContext).pop(_GuideSkipChoice.keep),
              ),
            ],
          ),
        );
      },
    );

    return result ?? _GuideSkipChoice.clean;
  }

  void _setWaiting(bool value) {
    if (isWaitingForScreen.value == value) return;
    isWaitingForScreen.value = value;
  }

  void dispose() {
    _showcase?.unregister();
    _showcase = null;
    isWaitingForScreen.dispose();
  }
}
