import 'dart:async';

import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de S21 "¿Qué vas a hornear?" (paso 1 de 3).
class BakeSelectViewModel extends BaseViewModel with NavigatorMixin {
  BakeSelectViewModel(this._catalogRepository);

  final CatalogRepository _catalogRepository;

  List<ProductWithStock> _products = const [];
  int _selectedProductIndex = 0;
  List<RecipeVersionSummary> _versions = const [];
  int _selectedVersionIndex = 0;
  bool _loadingVersions = false;
  bool _offeredCreateRecipe = false;

  List<ProductWithStock> get products => _products;
  int get selectedProductIndex => _selectedProductIndex;
  List<RecipeVersionSummary> get versions => _versions;
  int get selectedVersionIndex => _selectedVersionIndex;
  bool get loadingVersions => _loadingVersions;

  ProductWithStock? get selectedProduct =>
      _products.isEmpty ? null : _products[_selectedProductIndex];

  RecipeVersionSummary? get selectedVersion =>
      _versions.isEmpty ? null : _versions[_selectedVersionIndex];

  Future<void> init() async {
    await runBusyFuture(_loadProducts());
    // Sin recetas: abrir de una el editor para crear la primera.
    if (_products.isEmpty && !_offeredCreateRecipe) {
      _offeredCreateRecipe = true;
      unawaited(openCreateRecipe());
    }
    // Avisa a la guía: los controles ya están montados.
    notifyGuideSegmentReady('bake_select');
  }

  Future<void> _loadProducts() async {
    _products = await _catalogRepository.getProductsWithHomeStock();
    _selectedProductIndex = 0;
    if (_products.isNotEmpty) {
      await _loadVersionsFor(_products.first.product.id);
    } else {
      _versions = const [];
    }
    notifyListeners();
  }

  Future<void> selectProduct(int index) async {
    if (index < 0 || index >= _products.length) return;
    if (_selectedProductIndex == index) return;
    _selectedProductIndex = index;
    _loadingVersions = true;
    notifyListeners();
    await _loadVersionsFor(_products[index].product.id);
    _loadingVersions = false;
    notifyListeners();
  }

  Future<void> _loadVersionsFor(String productId) async {
    _versions = await _catalogRepository.getVersionsForProduct(productId);
    final bestIndex = _versions.indexWhere((v) => v.isBest);
    _selectedVersionIndex = bestIndex >= 0 ? bestIndex : 0;
  }

  void selectVersion(int index) {
    if (index < 0 || index >= _versions.length) return;
    _selectedVersionIndex = index;
    notifyListeners();
  }

  /// Sin recetas: lleva al editor para crear la primera.
  Future<void> openCreateRecipe() async {
    await navigationService.navigateToProductEditorView();
    await _loadProducts();
  }

  void closeFlow() => navigationService.back();

  Future<void> continueToIngredients() async {
    final version = selectedVersion;
    if (version == null) return;
    final detail = await runBusyFuture(
      _catalogRepository.getVersionDetail(version.id),
    );
    if (detail == null) return;

    // Misma conversión que el mapper: sin buyUnit/factor el costo se infla
    // (p. ej. 500 g × precio/lb como si fueran 500 lb).
    final draft = buildBatchDraftFromDetail(detail).copyWith(
      extraCosts: const [
        BatchExtraCost(id: 'gas', label: 'Gas', amountCup: 150),
        BatchExtraCost(id: 'bags', label: 'Bolsas', amountCup: 60),
      ],
    );

    await navigationService.navigateToBakeIngredientsView(
      draft: draft,
      previousBatchNumber: detail.previousBatchNumber,
      inheritedStages: detail.inheritedStagesFromPreviousBatch,
    );
  }

  /// Tanda ya hecha fuera de la app: costo + almacén, sin temporizador.
  Future<void> openRecordBatch() async {
    final version = selectedVersion;
    if (version == null) return;
    final detail = await runBusyFuture(
      _catalogRepository.getVersionDetail(version.id),
    );
    if (detail == null) return;
    await navigationService.navigateToRecordBatchView(
      draft: buildBatchDraftFromDetail(detail),
    );
  }
}
