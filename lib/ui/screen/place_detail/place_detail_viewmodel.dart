import 'dart:async';

import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/commerce/models.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/commerce/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de S62 (Detalle de lugar) con frescura, sugerencia e historial de cuadres.
class PlaceDetailViewModel extends BaseViewModel with NavigatorMixin {
  PlaceDetailViewModel(this._commerceRepository, this._batchRepository) {
    _commerceSub = _commerceRepository.watchChanges.listen((_) => load());
    _batchSub = _batchRepository.watchChanges.listen((_) => load());
  }

  final CommerceRepository _commerceRepository;
  final BatchRepository _batchRepository;
  StreamSubscription<void>? _commerceSub;
  StreamSubscription<void>? _batchSub;

  String? _sellingPointId;
  PlaceDetail? _detail;
  bool _loadFailed = false;

  PlaceDetail? get detail => _detail;
  @override
  bool get hasError => _loadFailed;

  Future<void> init(String sellingPointId) async {
    _sellingPointId = sellingPointId;
    await load();
    // Avisa a la guía: los controles ya están montados.
    if (_detail != null) notifyGuideSegmentReady('place_detail');
  }

  Future<void> load() async {
    final id = _sellingPointId;
    if (id == null) return;
    _loadFailed = false;
    try {
      _detail = await runBusyFuture(
        _commerceRepository.getPlaceDetail(id),
        busyObject: 'place_detail_load',
      );
    } catch (_) {
      _loadFailed = true;
    }
    notifyListeners();
  }

  void goBack() {
    navigationService.back();
  }

  void openEdit() {
    final id = _sellingPointId;
    if (id == null) return;
    navigationService.navigateToPlaceEditorView(sellingPointId: id);
  }

  void openSettle() {
    final id = _sellingPointId;
    if (id == null) return;
    navigationService.navigateToSettlementView(initialSellingPointId: id);
  }

  void openDeliver({String? prefillProductId, int? prefillUnits}) {
    final id = _sellingPointId;
    if (id == null) return;
    navigationService.navigateToDeliverView(
      initialSellingPointId: id,
      prefillProductId: prefillProductId,
      prefillUnits: prefillUnits,
    );
  }

  void openReturn() {
    final id = _sellingPointId;
    if (id == null) return;
    navigationService.navigateToPlaceReturnView(sellingPointId: id);
  }

  void openLogLoss() {
    final id = _sellingPointId;
    if (id == null) return;
    navigationService.navigateToLossView(
      initialSellingPointId: id,
      initialReason: LossReason.stale,
    );
  }

  @override
  void dispose() {
    _commerceSub?.cancel();
    _batchSub?.cancel();
    super.dispose();
  }
}
