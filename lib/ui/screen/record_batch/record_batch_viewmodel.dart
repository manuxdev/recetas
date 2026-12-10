import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/device/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de «Ya lo hice»: registra una tanda terminada sin horno ni QC largo.
class RecordBatchViewModel extends BaseViewModel with NavigatorMixin {
  RecordBatchViewModel(
    this._batchRepository,
    this._catalogRepository,
    this._notificationsRepository,
  );

  final BatchRepository _batchRepository;
  final CatalogRepository _catalogRepository;
  final NotificationsRepository _notificationsRepository;

  late NewBatchDraft _baseDraft;
  late NewBatchDraft _draft;
  int _goodUnits = 1;
  int _defectiveUnits = 0;
  List<BatchStockPreviewLine> _stockPreview = const [];
  bool _ready = false;

  NewBatchDraft get draft => _draft;
  int get goodUnits => _goodUnits;
  int get defectiveUnits => _defectiveUnits;
  List<BatchStockPreviewLine> get stockPreview => _stockPreview;
  List<BatchStockPreviewLine> get shortageLines =>
      _stockPreview.where((e) => e.hasShortage).toList();
  bool get isReady => _ready;

  int get totalMade => _goodUnits + _defectiveUnits;

  int get estimatedUnitCostCup =>
      _goodUnits > 0 ? (_draft.totalCostCup / _goodUnits).round() : 0;

  bool get canSave =>
      _ready && _goodUnits > 0 && !busy('record_batch_save');

  Future<void> init({required NewBatchDraft draft}) async {
    _baseDraft = draft;
    final seedUnits = draft.expectedUnits.clamp(1, 9999);
    _goodUnits = seedUnits;
    _defectiveUnits = 0;
    _applyScale();
    await _refreshStockPreview();
    _ready = true;
    notifyListeners();
  }

  Future<void> setGoodUnits(int units) async {
    final next = units.clamp(1, 9999);
    if (next == _goodUnits) return;
    _goodUnits = next;
    _applyScale();
    await _refreshStockPreview();
    notifyListeners();
  }

  Future<void> setDefectiveUnits(int units) async {
    final next = units.clamp(0, 9999);
    if (next == _defectiveUnits) return;
    _defectiveUnits = next;
    _applyScale();
    await _refreshStockPreview();
    notifyListeners();
  }

  void _applyScale() {
    final base = _baseDraft.baseYield <= 0 ? 1 : _baseDraft.baseYield;
    final total = totalMade;
    _draft = _baseDraft.copyWith(
      expectedUnits: total,
      multiplier: total / base,
    );
  }

  Future<void> _refreshStockPreview() async {
    _stockPreview = await _catalogRepository.getBatchStockPreview(
      versionId: _draft.versionId,
      multiplier: _draft.multiplier,
    );
  }

  void goBack() => navigationService.back();

  /// Guarda la tanda completed. La UI muestra el snack y luego [openSavedBatch].
  Future<Batch?> save() async {
    if (!canSave) return null;
    final batch = await runBusyFuture(
      _batchRepository.recordCompletedBatch(
        _draft,
        goodUnits: _goodUnits,
        defectiveUnits: _defectiveUnits,
      ),
      busyObject: 'record_batch_save',
    );
    await _notificationsRepository.playSound(BakerySound.batchSaved);
    return batch;
  }

  Future<void> openSavedBatch(String batchId) {
    return navigationService.replaceWithBatchDetailView(batchId: batchId);
  }
}
