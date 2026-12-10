import 'package:recetas/domain/model/commerce/models.dart';
import 'package:recetas/domain/repository/commerce/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de S33 "Detalle de venta": consulta simple o mixta, edición
/// in-place con recálculo de ganancia y borrado seguro con respaldo Deshacer.
class SaleDetailViewModel extends BaseViewModel with NavigatorMixin {
  SaleDetailViewModel(this._commerceRepository);

  final CommerceRepository _commerceRepository;

  late String _saleOrGroupId;
  SaleDetail? _detail;
  bool _hasLoaded = false;
  bool _hasError = false;

  // Modo edición in-place (para ventas de un solo producto)
  bool _isEditing = false;
  int _editUnits = 1;
  int _editUnitPriceCup = 100;
  PaymentMethod _editPaymentMethod = PaymentMethod.cash;

  // Estado tras borrar (permite deshacer durante 5 segundos)
  bool _isDeleted = false;
  int _deletedUnitsCount = 0;
  List<SaleRowBackup> _deletedBackup = const [];

  SaleDetail? get detail => _detail;
  bool get hasLoaded => _hasLoaded;
  @override
  bool get hasError => _hasError;
  bool get isEditing => _isEditing;
  bool get isDeleted => _isDeleted;
  int get deletedUnitsCount => _deletedUnitsCount;
  bool get canEdit => _detail != null && !_detail!.isMixed && !_isDeleted;

  int get editUnits => _editUnits;
  int get editUnitPriceCup => _editUnitPriceCup;
  PaymentMethod get editPaymentMethod => _editPaymentMethod;

  int get displayAmountCup => _isEditing
      ? (_editUnits * _editUnitPriceCup)
      : (_detail?.totalAmountCup ?? 0);

  int get displayProfitCup {
    final d = _detail;
    if (d == null) return 0;
    if (!_isEditing) return d.profitCup;
    final avgCost = d.averageUnitCostCup;
    return displayAmountCup - (_editUnits * avgCost);
  }

  Future<void> init(String saleOrGroupId) async {
    _saleOrGroupId = saleOrGroupId;
    await load();
  }

  Future<void> load() async {
    _hasError = false;
    try {
      final loaded = await runBusyFuture(
        _commerceRepository.getSaleDetail(_saleOrGroupId),
        busyObject: 'sale_detail_load',
      );
      _detail = loaded;
      _hasLoaded = true;
      notifyListeners();
    } catch (_) {
      _hasError = true;
      notifyListeners();
    }
  }

  void startEdit() {
    final d = _detail;
    if (d == null || d.isMixed || d.lines.isEmpty) return;
    final line = d.lines.first;
    _editUnits = line.units;
    _editUnitPriceCup = line.unitPriceCup;
    _editPaymentMethod = d.paymentMethod;
    _isEditing = true;
    notifyListeners();
  }

  void cancelEdit() {
    _isEditing = false;
    notifyListeners();
  }

  void setEditUnits(int next) {
    _editUnits = next.clamp(1, 9999);
    notifyListeners();
  }

  void setEditUnitPrice(int next) {
    _editUnitPriceCup = next.clamp(1, 999999);
    notifyListeners();
  }

  void setEditPaymentMethod(PaymentMethod method) {
    _editPaymentMethod = method;
    notifyListeners();
  }

  Future<int?> saveEdit() async {
    final d = _detail;
    if (d == null || d.lines.isEmpty || !_isEditing) return null;
    final newTotal = _editUnits * _editUnitPriceCup;
    final updated = await runBusyFuture(
      _commerceRepository.updateSingleProductSale(
        UpdateSaleDraft(
          saleGroupId: d.saleGroupId,
          productId: d.lines.first.productId,
          newUnits: _editUnits,
          newTotalAmountCup: newTotal,
          paymentMethod: _editPaymentMethod,
        ),
      ),
      busyObject: 'sale_detail_save',
    );
    _detail = updated;
    _isEditing = false;
    notifyListeners();
    return updated?.totalAmountCup;
  }

  Future<bool> deleteSale() async {
    final d = _detail;
    if (d == null || _isDeleted) return false;
    final backup = await runBusyFuture(
      _commerceRepository.deleteSaleGroup(d.saleGroupId),
      busyObject: 'sale_detail_delete',
    );
    _deletedBackup = backup;
    _deletedUnitsCount = d.totalUnits;
    _isDeleted = true;
    _isEditing = false;
    notifyListeners();
    return true;
  }

  Future<void> undoDelete() async {
    if (_deletedBackup.isEmpty) return;
    final rows = _deletedBackup;
    _deletedBackup = const [];
    await runBusyFuture(
      _commerceRepository.restoreSaleRows(rows),
      busyObject: 'sale_detail_undo',
    );
    _isDeleted = false;
    await load();
  }

  void goBack() => navigationService.back();
}
