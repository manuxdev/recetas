import 'dart:async';

import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de S41 Producto (versiones, costo vs precio, comparación y horneado).
class ProductDetailViewModel extends BaseViewModel with NavigatorMixin {
  ProductDetailViewModel(this._catalogRepository) {
    _catalogSub = _catalogRepository.watchChanges.listen(
      (_) => unawaited(load()),
    );
  }

  final CatalogRepository _catalogRepository;
  StreamSubscription<void>? _catalogSub;

  late String _productId;
  RecipeBookItem? _bookItem;
  List<RecipeVersionSummary> _versions = const [];
  bool _comparing = false;
  List<String> _selectedIds = const [];
  bool _hasLoaded = false;
  bool _hasError = false;

  RecipeBookItem? get bookItem => _bookItem;
  List<RecipeVersionSummary> get versions => _versions;
  bool get isComparing => _comparing;
  List<String> get selectedIds => _selectedIds;
  bool get hasLoaded => _hasLoaded;
  @override
  bool get hasError => _hasError;

  RecipeVersionSummary? get bestVersion =>
      _versions.isEmpty ? null : _versions.first;

  bool get canCompare => _versions.length >= 2;
  bool get canConfirmCompare => _selectedIds.length >= 2;

  Future<void> init(String productId) async {
    _productId = productId;
    await load();
    // Avisa a la guía: los controles ya están montados.
    if (_hasLoaded) notifyGuideSegmentReady('product_detail');
  }

  Future<void> load() async {
    _hasError = false;
    try {
      final results = await runBusyFuture(
        Future.wait([
          _catalogRepository.getRecipeBookItem(_productId),
          _catalogRepository.getVersionsForProduct(_productId),
        ]),
      );
      _bookItem = results[0] as RecipeBookItem?;
      _versions = results[1] as List<RecipeVersionSummary>;
      _selectedIds = _selectedIds
          .where((id) => _versions.any((v) => v.id == id))
          .toList();
      _hasLoaded = true;
      notifyListeners();
    } catch (_) {
      _hasError = true;
      notifyListeners();
    }
  }

  void toggleCompareMode() {
    if (!canCompare) return;
    _comparing = !_comparing;
    if (_comparing && _selectedIds.isEmpty) {
      _selectedIds = _versions.take(2).map((v) => v.id).toList();
    }
    notifyListeners();
  }

  void onVersionTap(RecipeVersionSummary version) {
    if (_comparing) {
      final next = List<String>.from(_selectedIds);
      if (next.contains(version.id)) {
        next.remove(version.id);
      } else if (next.length < 3) {
        next.add(version.id);
      }
      _selectedIds = next;
      notifyListeners();
      return;
    }
    navigationService.navigateToVersionDetailView(versionId: version.id);
  }

  void openEditProduct() {
    navigationService.navigateToProductEditorView(productId: _productId);
  }

  void openNewVersion() {
    navigationService.navigateToVersionEditorView(
      productId: _productId,
      baseVersionId: bestVersion?.id,
      isInitialVersion: _versions.isEmpty,
    );
  }

  Future<void> onBottomAction() async {
    if (_comparing) {
      if (!canConfirmCompare) return;
      final picked = List<String>.from(_selectedIds);
      _comparing = false;
      notifyListeners();
      await navigationService.navigateToCompareVersionsView(
        productId: _productId,
        initialVersionIds: picked,
      );
      return;
    }

    final best = bestVersion;
    if (best == null) {
      openNewVersion();
      return;
    }

    final detail = await runBusyFuture(
      _catalogRepository.getVersionDetail(best.id),
    );
    if (detail == null) return;
    await navigationService.navigateToBakeIngredientsView(
      draft: buildBatchDraftFromDetail(detail),
      previousBatchNumber: detail.previousBatchNumber,
      inheritedStages: detail.inheritedStagesFromPreviousBatch,
    );
  }

  /// Tanda ya hecha con la mejor versión (sin temporizador).
  Future<void> recordAlreadyBaked() async {
    final best = bestVersion;
    if (best == null) return;
    final detail = await runBusyFuture(
      _catalogRepository.getVersionDetail(best.id),
    );
    if (detail == null) return;
    await navigationService.navigateToRecordBatchView(
      draft: buildBatchDraftFromDetail(detail),
    );
  }

  void goBack() => navigationService.back();

  @override
  void dispose() {
    _catalogSub?.cancel();
    super.dispose();
  }
}
