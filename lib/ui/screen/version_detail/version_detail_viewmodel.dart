import 'dart:async';

import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:stacked/stacked.dart';

enum VersionDetailTab { recipe, history }

/// ViewModel de S42 Detalle de versión (costo de hoy, receta e historial).
class VersionDetailViewModel extends BaseViewModel with NavigatorMixin {
  VersionDetailViewModel(this._catalogRepository) {
    _catalogSub = _catalogRepository.watchChanges.listen(
      (_) => unawaited(load()),
    );
  }

  final CatalogRepository _catalogRepository;
  StreamSubscription<void>? _catalogSub;

  late String _versionId;
  VersionFullStats? _stats;
  VersionDetailTab _tab = VersionDetailTab.recipe;
  bool _hasLoaded = false;
  bool _hasError = false;

  VersionFullStats? get stats => _stats;
  VersionDetailTab get tab => _tab;
  bool get hasLoaded => _hasLoaded;
  @override
  bool get hasError => _hasError;

  Future<void> init(String versionId) async {
    _versionId = versionId;
    await load();
  }

  Future<void> load() async {
    _hasError = false;
    try {
      _stats = await runBusyFuture(
        _catalogRepository.getVersionFullStats(_versionId),
      );
      _hasLoaded = true;
      notifyListeners();
    } catch (_) {
      _hasError = true;
      notifyListeners();
    }
  }

  void setTab(VersionDetailTab next) {
    if (_tab == next) return;
    _tab = next;
    notifyListeners();
  }

  void openEditVersion() {
    final s = _stats;
    if (s == null) return;
    navigationService.navigateToVersionEditorView(
      productId: s.product.id,
      baseVersionId: s.summary.id,
    );
  }

  Future<void> bakeThisVersion() async {
    final detail = await runBusyFuture(
      _catalogRepository.getVersionDetail(_versionId),
    );
    if (detail == null) return;
    await navigationService.navigateToBakeIngredientsView(
      draft: buildBatchDraftFromDetail(detail),
      previousBatchNumber: detail.previousBatchNumber,
      inheritedStages: detail.inheritedStagesFromPreviousBatch,
    );
  }

  /// Registra una tanda ya hecha con esta versión (sin temporizador).
  Future<void> recordAlreadyBaked() async {
    final detail = await runBusyFuture(
      _catalogRepository.getVersionDetail(_versionId),
    );
    if (detail == null) return;
    await navigationService.navigateToRecordBatchView(
      draft: buildBatchDraftFromDetail(detail),
    );
  }

  void openBatchDetail(String batchId) {
    navigationService.navigateToBatchDetailView(batchId: batchId);
  }

  /// Borra la versión si no tiene tandas y no es la única del producto.
  /// La UI muestra el snack y luego hace [goBack] si el resultado es `deleted`.
  Future<DeleteRecipeVersionResult> deleteVersion() {
    return runBusyFuture(
      _catalogRepository.deleteRecipeVersion(_versionId),
      busyObject: 'version_detail_delete',
    );
  }

  void goBack() => navigationService.back();

  @override
  void dispose() {
    _catalogSub?.cancel();
    super.dispose();
  }
}
