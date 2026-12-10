import 'dart:async';

import 'package:recetas/app/app.router.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:recetas/domain/model/settings/models.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/device/repositories.dart';
import 'package:recetas/domain/repository/settings/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:stacked/stacked.dart';

/// Opción predefinida de gasto extra en S23.
class ExtraCostCatalogItem {
  const ExtraCostCatalogItem({
    required this.id,
    required this.labelKey,
    required this.defaultAmountCup,
  });

  final String id;
  final String labelKey;
  final int defaultAmountCup;
}

/// ViewModel de S23 "Horneado y gastos" (paso 3 de 3).
class BakeOvenViewModel extends BaseViewModel with NavigatorMixin {
  BakeOvenViewModel(
    this._batchRepository,
    this._catalogRepository,
    this._settingsRepository,
    this._notificationsRepository,
  );

  final BatchRepository _batchRepository;
  final CatalogRepository _catalogRepository;
  final SettingsRepository _settingsRepository;
  final NotificationsRepository _notificationsRepository;

  late NewBatchDraft _draft;
  int? _previousBatchNumber;
  bool _inheritedStages = false;

  static const List<ExtraCostCatalogItem> standardExtras = [
    ExtraCostCatalogItem(id: 'gas', labelKey: 'gas', defaultAmountCup: 150),
    ExtraCostCatalogItem(id: 'power', labelKey: 'power', defaultAmountCup: 80),
    ExtraCostCatalogItem(id: 'bags', labelKey: 'bags', defaultAmountCup: 60),
    ExtraCostCatalogItem(
      id: 'transport',
      labelKey: 'transport',
      defaultAmountCup: 100,
    ),
  ];

  NewBatchDraft get draft => _draft;
  int? get previousBatchNumber => _previousBatchNumber;
  bool get inheritedStages => _inheritedStages;

  int get firstStageMinutes =>
      _draft.stages.isNotEmpty ? _draft.stages.first.minutes : 10;

  void init({
    required NewBatchDraft draft,
    int? previousBatchNumber,
    required bool inheritedStages,
  }) {
    var seededDraft = draft;
    if (seededDraft.extraCosts.isEmpty) {
      final defaultIds = _settingsRepository.current.defaultExtraIds;
      final defaults = standardExtras
          .where((item) => defaultIds.contains(item.id))
          .map(
            (item) => BatchExtraCost(
              id: item.id,
              label: item.labelKey,
              amountCup: item.defaultAmountCup,
            ),
          )
          .toList();
      if (defaults.isNotEmpty) {
        seededDraft = seededDraft.copyWith(extraCosts: defaults);
      }
    }
    _draft = seededDraft;
    _previousBatchNumber = previousBatchNumber;
    _inheritedStages = inheritedStages;
    notifyListeners();
    // Avisa a la guía: los controles ya están montados.
    notifyGuideSegmentReady('bake_oven');
  }

  void setExpectedUnits(int units) {
    _draft = _draft.copyWith(expectedUnits: units.clamp(1, 9999));
    notifyListeners();
  }

  void adjustStageMinutes(int stageIndex, int delta) {
    if (stageIndex < 0 || stageIndex >= _draft.stages.length) return;
    final list = List<RecipeStage>.from(_draft.stages);
    final current = list[stageIndex];
    final nextMin = (current.minutes + delta).clamp(1, 240);
    list[stageIndex] = current.copyWith(minutes: nextMin);
    _draft = _draft.copyWith(stages: list);
    notifyListeners();
  }

  bool isExtraSelected(String id) => _draft.extraCosts.any((e) => e.id == id);

  void toggleStandardExtra(String id, String localizedLabel, int amountCup) {
    final list = List<BatchExtraCost>.from(_draft.extraCosts);
    final idx = list.indexWhere((e) => e.id == id);
    if (idx >= 0) {
      list.removeAt(idx);
    } else {
      list.add(
        BatchExtraCost(id: id, label: localizedLabel, amountCup: amountCup),
      );
    }
    _draft = _draft.copyWith(extraCosts: list);
    notifyListeners();
  }

  void addCustomExtra({required String label, required int amountCup}) {
    final trimmed = label.trim();
    if (trimmed.isEmpty) return;
    final list = List<BatchExtraCost>.from(_draft.extraCosts)
      ..add(
        BatchExtraCost(
          id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
          label: trimmed,
          amountCup: amountCup,
        ),
      );
    _draft = _draft.copyWith(extraCosts: list);
    notifyListeners();
  }

  void goBack() => navigationService.back();

  Future<void> startOven() async {
    // Durante la guía no pedimos avisos aquí: ya se preguntaron al inicio.
    final guideActive =
        getIt.isRegistered<GuideCoordinator>() &&
        getIt<GuideCoordinator>().isTourActive;
    if (!guideActive &&
        _settingsRepository.current.notificationPermission ==
            AppNotificationPermissionState.unasked) {
      await navigationService.navigateToNotificationPermissionView(
        fromBakeFlow: true,
        autoContinue: true,
      );
    }
    var started = await runBusyFuture(
      _batchRepository.startBakingBatch(_draft),
    );
    // Asegura fin de etapa en el futuro antes de avisar / navegar al timer.
    final healed = await _batchRepository.healStageEndsAtIfNeeded(started.id);
    if (healed != null) started = healed;

    await _notificationsRepository.playSound(BakerySound.ovenStart);

    // Un solo salto al temporizador (shell→push a veces se perdía). Deja el
    // Shell debajo para que Minimizar cierre S24 deslizando hacia abajo.
    unawaited(
      navigationService.pushNamedAndRemoveUntil(
        Routes.ovenTimerView,
        predicate: (route) => route.settings.name == Routes.shellView,
        arguments: OvenTimerViewArguments(batchId: started.id),
      ),
    );

    // Avisos en segundo plano: no pueden bloquear ni tumbar la navegación.
    unawaited(_scheduleOvenAlerts(started));
  }

  Future<void> _scheduleOvenAlerts(Batch started) async {
    try {
      if (_settingsRepository.current.notificationPermission !=
          AppNotificationPermissionState.granted) {
        return;
      }
      final isEn = _settingsRepository.current.languageCode == 'en';
      if (started.stageEndsAt != null && started.status == BatchStatus.baking) {
        final ends = started.stageEndsAt!;
        final stageName =
            started.currentStage?.name ?? (isEn ? 'Bake' : 'Horno');
        final hh = ends.hour.toString().padLeft(2, '0');
        final mm = ends.minute.toString().padLeft(2, '0');
        await _notificationsRepository.scheduleOvenTimer(
          batchId: started.id,
          title: isEn
              ? 'Oven ready · ${started.shortLabel}'
              : 'Listo el horno · ${started.shortLabel}',
          body: isEn
              ? 'Stage «$stageName» finished. Tap to check your batch.'
              : 'Terminó la etapa «$stageName». Toca para revisar tu tanda.',
          fireAt: ends,
        );
        await _notificationsRepository.showOngoingOvenTimer(
          batchId: started.id,
          title: isEn
              ? 'In the oven · ${started.shortLabel}'
              : 'En el horno · ${started.shortLabel}',
          body: isEn
              ? 'Stage «$stageName» · ready at $hh:$mm'
              : 'Etapa «$stageName» · listo a las $hh:$mm',
          endsAt: ends,
          startedAt: started.stageStartedAt,
          doneLabel: isEn
              ? '${started.shortLabel} ready!'
              : '¡Listo ${started.shortLabel}!',
          addMinutesLabel: '+5 min',
        );
      }

      final shopping = await _catalogRepository.getShoppingList();
      if (shopping.isNotEmpty) {
        await _notificationsRepository.notifyLowStockItems(
          supplyNames: shopping.map((e) => e.supplyName).toList(),
          isEn: isEn,
        );
      }
    } catch (_) {
      // Silencio: la tanda ya está en el horno y S24 visible.
    }
  }
}
