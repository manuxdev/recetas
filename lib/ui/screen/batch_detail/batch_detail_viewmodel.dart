import 'dart:async';

import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/commerce/repositories.dart';
import 'package:recetas/domain/repository/device/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de S27 "Detalle de tanda": vida completa de una tanda horneada,
/// desglose de costo real, barra de distribución, calidad con nota de voz y movimientos.
class BatchDetailViewModel extends BaseViewModel with NavigatorMixin {
  BatchDetailViewModel(
    this._batchRepository,
    this._commerceRepository,
    this._mediaRepository,
  ) {
    _batchSub = _batchRepository.watchChanges.listen((_) => unawaited(load()));
    _commerceSub = _commerceRepository.watchChanges.listen(
      (_) => unawaited(load()),
    );
  }

  static const Duration _playTick = Duration(milliseconds: 100);

  final BatchRepository _batchRepository;
  final CommerceRepository _commerceRepository;
  final MediaRepository _mediaRepository;

  StreamSubscription<void>? _batchSub;
  StreamSubscription<void>? _commerceSub;

  late String _batchId;
  BatchDetail? _detail;
  bool _hasLoaded = false;
  bool _hasError = false;

  // Reproducción simulada de nota de voz de la tanda (C12)
  bool _isPlayingVoice = false;
  double _voiceProgress = 0;
  Timer? _voiceTimer;

  BatchDetail? get detail => _detail;
  bool get hasLoaded => _hasLoaded;
  @override
  bool get hasError => _hasError;
  bool get isPlayingVoice => _isPlayingVoice;
  double get voiceProgress => _voiceProgress;

  Future<void> init(String batchId) async {
    _batchId = batchId;
    await load();
  }

  Future<void> load() async {
    _hasError = false;
    try {
      _detail = await runBusyFuture(
        _batchRepository.getBatchDetail(_batchId),
        busyObject: 'batch_detail_load',
      );
      _hasLoaded = true;
      notifyListeners();
    } catch (_) {
      _hasError = true;
      notifyListeners();
    }
  }

  Future<void> toggleVoicePlay() async {
    final qc = _detail?.batch.qualityCheck;
    final durSec = qc?.voiceNoteDurationSec;
    if (durSec == null || durSec <= 0) return;
    if (_isPlayingVoice) {
      _voiceTimer?.cancel();
      await _mediaRepository.stopAudioPlayback();
      _isPlayingVoice = false;
      notifyListeners();
      return;
    }
    if (_voiceProgress >= 1.0) {
      _voiceProgress = 0;
    }
    _isPlayingVoice = true;
    notifyListeners();

    final path = qc?.voiceNotePath;
    if (path != null && path.isNotEmpty) {
      final started = await _mediaRepository.playAudioFile(
        path,
        onProgress: (p) {
          _voiceProgress = p;
          notifyListeners();
        },
        onComplete: () {
          _isPlayingVoice = false;
          _voiceProgress = 1.0;
          notifyListeners();
        },
      );
      if (started) return;
    }

    // Respaldo visual si es una nota de voz de datos de ejemplo sin archivo local.
    final step = 0.1 / durSec;
    _voiceTimer = Timer.periodic(_playTick, (_) {
      final next = _voiceProgress + step;
      if (next >= 1.0) {
        _voiceTimer?.cancel();
        _voiceProgress = 1.0;
        _isPlayingVoice = false;
      } else {
        _voiceProgress = next;
      }
      notifyListeners();
    });
  }

  void openChanges() {
    navigationService.navigateToBatchEventsView(batchId: _batchId);
  }

  void openQualityCheck() {
    navigationService.navigateToQualityCheckView(batchId: _batchId);
  }

  void openCreateNewVersion() {
    final b = _detail?.batch;
    if (b == null) return;
    navigationService.navigateToVersionEditorView(
      productId: b.productId,
      baseVersionId: b.versionId,
    );
  }

  void openQuickSale() {
    final b = _detail?.batch;
    if (b == null) return;
    navigationService.navigateToQuickSaleView(initialProductId: b.productId);
  }

  void openDeliver() {
    navigationService.navigateToDeliverView();
  }

  void openLogLoss() {
    final b = _detail?.batch;
    if (b == null) return;
    navigationService.navigateToLossView(initialProductId: b.productId);
  }

  void openMovement(BatchMovement movement) {
    if (movement.kind == BatchMovementKind.homeSale &&
        movement.saleGroupId != null) {
      navigationService.navigateToSaleDetailView(
        saleOrGroupId: movement.saleGroupId!,
      );
    }
  }

  /// Borra la tanda solo si no tiene ventas, entregas ni pérdidas.
  /// La UI muestra el snack y luego hace [goBack] si el resultado es `deleted`.
  Future<DeleteBatchResult> deleteBatch() {
    return runBusyFuture(
      _batchRepository.deleteBatchIfUnused(_batchId),
      busyObject: 'batch_detail_delete',
    );
  }

  /// Reescribe costos congelados con conversiones correctas; no toca movimientos.
  Future<int?> recalculateCost() async {
    final updated = await runBusyFuture(
      _batchRepository.recalculateBatchCost(_batchId),
      busyObject: 'batch_detail_recalc',
    );
    if (updated == null) return null;
    _detail = updated;
    notifyListeners();
    return updated.batch.totalCostCup;
  }

  void goBack() => navigationService.back();

  @override
  void dispose() {
    _voiceTimer?.cancel();
    unawaited(_mediaRepository.stopAudioPlayback());
    _batchSub?.cancel();
    _commerceSub?.cancel();
    super.dispose();
  }
}
