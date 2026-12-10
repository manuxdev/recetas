import 'dart:async';

import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/domain/model/onboarding/models.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/commerce/repositories.dart';
import 'package:recetas/domain/repository/onboarding/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de la pestaña Tandas (S20) con filtros por producto.
class BatchesViewModel extends BaseViewModel with NavigatorMixin {
  BatchesViewModel(
    this._batchRepository,
    this._commerceRepository,
    this._onboardingRepository,
  ) {
    _batchSub = _batchRepository.watchChanges.listen((_) => load());
    _commerceSub = _commerceRepository.watchChanges.listen((_) => load());
    _onboardingSub = _onboardingRepository.watch.listen((_) => load());
  }

  final BatchRepository _batchRepository;
  final CommerceRepository _commerceRepository;
  final OnboardingRepository _onboardingRepository;

  StreamSubscription<void>? _batchSub;
  StreamSubscription<void>? _commerceSub;
  StreamSubscription<OnboardingState>? _onboardingSub;

  List<Batch> _allBatches = const [];
  String? _selectedProductId;

  String? get selectedProductId => _selectedProductId;
  bool get hasAnyBatches => _allBatches.isNotEmpty;

  /// Pares únicos `(productId, productName)` presentes para los chips de filtro.
  List<(String, String)> get productFilters {
    final map = <String, String>{};
    for (final b in _allBatches) {
      map[b.productId] = b.productName;
    }
    return map.entries.map((e) => (e.key, e.value)).toList();
  }

  List<Batch> get _filtered => _selectedProductId == null
      ? _allBatches
      : _allBatches.where((b) => b.productId == _selectedProductId).toList();

  List<Batch> get bakingBatches =>
      _filtered.where((b) => b.status == BatchStatus.baking).toList();

  List<Batch> get pendingQcBatches =>
      _filtered.where((b) => b.status == BatchStatus.pendingQc).toList();

  List<Batch> get completedBatches =>
      _filtered.where((b) => b.status == BatchStatus.completed).toList();

  Future<void> init() => load();

  Future<void> load() async {
    _allBatches = await runBusyFuture(
      _batchRepository.getAllBatches(),
      busyObject: 'batches_load',
    );
    if (_selectedProductId != null &&
        !_allBatches.any((b) => b.productId == _selectedProductId)) {
      _selectedProductId = null;
    }
    notifyListeners();
    notifyGuideSegmentReady('bake_tab');
  }

  void selectProductFilter(String? productId) {
    _selectedProductId = productId;
    notifyListeners();
  }

  void openBakeFlow() {
    navigationService.navigateToBakeSelectView();
  }

  void openOvenTimer(Batch batch) {
    navigationService.navigateToOvenTimerView(batchId: batch.id);
  }

  void openQualityCheck(Batch batch) {
    navigationService.navigateToQualityCheckView(batchId: batch.id);
  }

  void openBatchDetail(Batch batch) {
    navigationService.navigateToBatchDetailView(batchId: batch.id);
  }

  @override
  void dispose() {
    _batchSub?.cancel();
    _commerceSub?.cancel();
    _onboardingSub?.cancel();
    super.dispose();
  }
}
