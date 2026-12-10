import 'package:recetas/domain/model/commerce/models.dart';
import 'package:recetas/domain/repository/commerce/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:stacked/stacked.dart';

/// Estado editable por producto en S65 (Traer de vuelta / pérdidas).
class ReturnProductState {
  const ReturnProductState({
    required this.unitStatus,
    this.unitsReturned = 0,
    this.unitsLost = 0,
  });

  final PlaceUnitStatus unitStatus;
  final int unitsReturned;
  final int unitsLost;

  int get stillThere => (unitStatus.unitsThere - unitsReturned - unitsLost)
      .clamp(0, unitStatus.unitsThere);

  ReturnProductState copyWith({int? unitsReturned, int? unitsLost}) {
    return ReturnProductState(
      unitStatus: unitStatus,
      unitsReturned: unitsReturned ?? this.unitsReturned,
      unitsLost: unitsLost ?? this.unitsLost,
    );
  }
}

/// ViewModel de S65 (Traer de vuelta) para devolver mercadería o anotar pérdidas.
class PlaceReturnViewModel extends BaseViewModel with NavigatorMixin {
  PlaceReturnViewModel(this._commerceRepository);

  final CommerceRepository _commerceRepository;

  String? _sellingPointId;
  PlaceDetail? _detail;
  bool _isLoading = false;
  bool _isSaving = false;
  bool _loadFailed = false;
  List<ReturnProductState> _lines = const [];

  PlaceDetail? get detail => _detail;
  String get placeName => _detail?.summary.point.name ?? '';
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  @override
  bool get hasError => _loadFailed;
  List<ReturnProductState> get lines => _lines;

  int get totalReturned =>
      _lines.fold<int>(0, (sum, l) => sum + l.unitsReturned);

  int get totalLost => _lines.fold<int>(0, (sum, l) => sum + l.unitsLost);

  int get lossCostCup => _lines.fold<int>(
    0,
    (sum, l) => sum + (l.unitsLost * l.unitStatus.unitCostCup),
  );

  bool get hasChanges => totalReturned > 0 || totalLost > 0;

  Future<void> init(String sellingPointId) async {
    _sellingPointId = sellingPointId;
    await load();
  }

  Future<void> load() async {
    final id = _sellingPointId;
    if (id == null) return;
    _isLoading = true;
    _loadFailed = false;
    notifyListeners();

    try {
      final fetched = await _commerceRepository.getPlaceDetail(id);
      _detail = fetched;
      _lines = (fetched?.currentUnits ?? const [])
          .map((u) => ReturnProductState(unitStatus: u))
          .toList();
    } catch (_) {
      _loadFailed = true;
    }

    _isLoading = false;
    notifyListeners();
  }

  void setReturned(String productId, int nextReturned) {
    _lines = _lines.map((line) {
      if (line.unitStatus.productId != productId) return line;
      final maxRet = line.unitStatus.unitsThere - line.unitsLost;
      final clamped = nextReturned.clamp(0, maxRet);
      return line.copyWith(unitsReturned: clamped);
    }).toList();
    notifyListeners();
  }

  void setLost(String productId, int nextLost) {
    _lines = _lines.map((line) {
      if (line.unitStatus.productId != productId) return line;
      final maxLost = line.unitStatus.unitsThere - line.unitsReturned;
      final clamped = nextLost.clamp(0, maxLost);
      return line.copyWith(unitsLost: clamped);
    }).toList();
    notifyListeners();
  }

  Future<RecordedPlaceReturn?> confirm() async {
    final id = _sellingPointId;
    if (id == null || !hasChanges) return null;

    _isSaving = true;
    notifyListeners();
    try {
      final result = await _commerceRepository.recordPlaceReturn(
        PlaceReturnDraft(
          sellingPointId: id,
          lines: _lines
              .map(
                (l) => PlaceReturnLineDraft(
                  productId: l.unitStatus.productId,
                  unitsReturned: l.unitsReturned,
                  unitsLost: l.unitsLost,
                ),
              )
              .toList(),
        ),
      );
      navigationService.back();
      return result;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void close() {
    navigationService.back();
  }
}
