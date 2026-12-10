import 'dart:async';

import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de S44 Comparar versiones lado a lado (2 a 3 versiones).
class CompareVersionsViewModel extends BaseViewModel with NavigatorMixin {
  CompareVersionsViewModel(this._catalogRepository) {
    _catalogSub = _catalogRepository.watchChanges.listen(
      (_) => unawaited(load()),
    );
  }

  final CatalogRepository _catalogRepository;
  StreamSubscription<void>? _catalogSub;

  late String _productId;
  Product? _product;
  List<VersionFullStats> _allStats = const [];
  List<String> _pickedIds = const [];
  bool _hasLoaded = false;
  bool _hasError = false;

  Product? get product => _product;
  List<VersionFullStats> get allStats => _allStats;
  List<String> get pickedIds => _pickedIds;
  bool get hasLoaded => _hasLoaded;
  @override
  bool get hasError => _hasError;

  List<VersionFullStats> get selectedStats =>
      _allStats.where((s) => _pickedIds.contains(s.summary.id)).toList();

  /// Índice dentro de [selectedStats] de la versión que más métricas gana.
  int get winnerIndex {
    final list = selectedStats;
    if (list.isEmpty) return 0;
    final wins = List<int>.filled(list.length, 0);

    final minCost = list
        .map((e) => e.todayUnitCostCup)
        .reduce((a, b) => a < b ? a : b);
    final maxRating = list
        .map((e) => e.summary.averageRating)
        .reduce((a, b) => a > b ? a : b);
    final minDef = list
        .map((e) => e.defectivePercent)
        .reduce((a, b) => a < b ? a : b);
    final minSell = list
        .map((e) => e.averageSellDays)
        .reduce((a, b) => a < b ? a : b);

    for (var i = 0; i < list.length; i++) {
      if (list[i].todayUnitCostCup == minCost) wins[i]++;
      if ((list[i].summary.averageRating - maxRating).abs() < 0.01) wins[i]++;
      if ((list[i].defectivePercent - minDef).abs() < 0.01) wins[i]++;
      if (minSell > 0 && (list[i].averageSellDays - minSell).abs() < 0.01) {
        wins[i]++;
      }
    }

    var bestIdx = 0;
    for (var i = 1; i < wins.length; i++) {
      if (wins[i] > wins[bestIdx]) bestIdx = i;
    }
    return bestIdx;
  }

  int winsCountFor(int index) {
    final list = selectedStats;
    if (index < 0 || index >= list.length) return 0;
    final item = list[index];
    var count = 0;
    final minCost = list
        .map((e) => e.todayUnitCostCup)
        .reduce((a, b) => a < b ? a : b);
    final maxRating = list
        .map((e) => e.summary.averageRating)
        .reduce((a, b) => a > b ? a : b);
    final minDef = list
        .map((e) => e.defectivePercent)
        .reduce((a, b) => a < b ? a : b);
    final minSell = list
        .map((e) => e.averageSellDays)
        .reduce((a, b) => a < b ? a : b);
    if (item.todayUnitCostCup == minCost) count++;
    if ((item.summary.averageRating - maxRating).abs() < 0.01) count++;
    if ((item.defectivePercent - minDef).abs() < 0.01) count++;
    if (minSell > 0 && (item.averageSellDays - minSell).abs() < 0.01) count++;
    return count;
  }

  Future<void> init(String productId, List<String> initialVersionIds) async {
    _productId = productId;
    _pickedIds = List<String>.from(initialVersionIds);
    await load();
  }

  Future<void> load() async {
    _hasError = false;
    try {
      final results = await runBusyFuture(
        Future.wait([
          _catalogRepository.getProductById(_productId),
          _catalogRepository.getVersionsForProduct(_productId),
        ]),
      );
      _product = results[0] as Product?;
      final versions = results[1] as List<RecipeVersionSummary>;
      _allStats = await runBusyFuture(
        _catalogRepository.getMultipleVersionFullStats(
          versions.map((v) => v.id).toList(),
        ),
      );
      _pickedIds = _pickedIds
          .where((id) => _allStats.any((s) => s.summary.id == id))
          .toList();
      if (_pickedIds.length < 2 && _allStats.length >= 2) {
        _pickedIds = _allStats.take(2).map((s) => s.summary.id).toList();
      }
      _hasLoaded = true;
      notifyListeners();
    } catch (_) {
      _hasError = true;
      notifyListeners();
    }
  }

  void togglePick(String versionId) {
    final next = List<String>.from(_pickedIds);
    if (next.contains(versionId)) {
      if (next.length <= 2) return;
      next.remove(versionId);
    } else if (next.length < 3) {
      next.add(versionId);
    }
    _pickedIds = next;
    notifyListeners();
  }

  Future<void> bakeWinner() async {
    final list = selectedStats;
    if (list.isEmpty) return;
    final winner = list[winnerIndex];
    final detail = await runBusyFuture(
      _catalogRepository.getVersionDetail(winner.summary.id),
    );
    if (detail == null) return;
    await navigationService.navigateToBakeIngredientsView(
      draft: buildBatchDraftFromDetail(detail),
      previousBatchNumber: detail.previousBatchNumber,
      inheritedStages: detail.inheritedStagesFromPreviousBatch,
    );
  }

  void goBack() => navigationService.back();

  @override
  void dispose() {
    _catalogSub?.cancel();
    super.dispose();
  }
}
