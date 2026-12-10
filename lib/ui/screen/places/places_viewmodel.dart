import 'dart:async';

import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/commerce/models.dart';
import 'package:recetas/domain/model/onboarding/models.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/commerce/repositories.dart';
import 'package:recetas/domain/repository/onboarding/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de S60 (Lugares de venta) con resumen en la calle y alertas por cobrar.
class PlacesViewModel extends BaseViewModel with NavigatorMixin {
  PlacesViewModel(
    this._commerceRepository,
    this._batchRepository,
    this._onboardingRepository,
  ) {
    _commerceSub = _commerceRepository.watchChanges.listen((_) => load());
    _batchSub = _batchRepository.watchChanges.listen((_) => load());
    _onboardingSub = _onboardingRepository.watch.listen((_) => load());
  }

  final CommerceRepository _commerceRepository;
  final BatchRepository _batchRepository;
  final OnboardingRepository _onboardingRepository;

  StreamSubscription<void>? _commerceSub;
  StreamSubscription<void>? _batchSub;
  StreamSubscription<OnboardingState>? _onboardingSub;

  List<SellingPointSummary> _places = const [];
  bool _isLoaded = false;
  bool _loadFailed = false;

  List<SellingPointSummary> get places => _places;
  bool get isLoaded => _isLoaded;
  @override
  bool get hasError => _loadFailed;

  int get totalUnitsOnStreet =>
      _places.fold<int>(0, (sum, p) => sum + p.unitsThere);

  int get totalOwedCup =>
      _places.fold<int>(0, (sum, p) => sum + p.amountOwedCup);

  Future<void> init() => load();

  Future<void> load() async {
    _loadFailed = false;
    try {
      _places = await runBusyFuture(
        _commerceRepository.getSellingPointsWithSummary(),
        busyObject: 'places_load',
      );
      _isLoaded = true;
    } catch (_) {
      _loadFailed = true;
    }
    notifyListeners();
    if (_isLoaded) notifyGuideSegmentReady('places_list');
  }

  void goBack() {
    navigationService.back();
  }

  void openPlaceDetail(String sellingPointId) {
    navigationService.navigateToPlaceDetailView(sellingPointId: sellingPointId);
  }

  void openNewPlace() {
    navigationService.navigateToPlaceEditorView();
  }

  void openDeliver() {
    navigationService.navigateToDeliverView();
  }

  @override
  void dispose() {
    _commerceSub?.cancel();
    _batchSub?.cancel();
    _onboardingSub?.cancel();
    super.dispose();
  }
}
