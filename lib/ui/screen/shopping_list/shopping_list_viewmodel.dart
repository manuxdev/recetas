import 'dart:async';

import 'package:recetas/app/app.router.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/device/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de S54 "Para comprar": agrupa insumos bajo mínimo y permite
/// copiar la lista o ir anotando compras en serie en S53.
class ShoppingListViewModel extends BaseViewModel with NavigatorMixin {
  ShoppingListViewModel(
    this._catalogRepository,
    this._notificationsRepository,
  ) {
    _catalogSub = _catalogRepository.watchChanges.listen((_) => load());
  }

  final CatalogRepository _catalogRepository;
  final NotificationsRepository _notificationsRepository;
  StreamSubscription<void>? _catalogSub;

  List<ShoppingListItem> _items = const [];
  final Set<String> _selectedIds = <String>{};
  bool _hasLoaded = false;
  bool _hasError = false;

  List<ShoppingListItem> get items => _items;
  Set<String> get selectedIds => _selectedIds;
  bool get hasLoaded => _hasLoaded;
  @override
  bool get hasError => _hasError;
  int get selectedCount => _selectedIds.length;

  int get selectedEstimatedCostCup {
    if (_items.isEmpty) return 0;
    final target = _selectedIds.isEmpty
        ? _items
        : _items.where((i) => _selectedIds.contains(i.supplyId));
    return target.fold<int>(0, (sum, item) => sum + item.estimatedCostCup);
  }

  Future<void> init() => load();

  Future<void> load() async {
    _hasError = false;
    notifyListeners();
    try {
      final loaded = await runBusyFuture(
        _catalogRepository.getShoppingList(),
        busyObject: 'shopping_list_load',
      );
      _items = loaded;
      final availableIds = loaded.map((e) => e.supplyId).toSet();
      if (!_hasLoaded) {
        // Inicia sin marcar para mostrar tarjetas listas para tachar al tocar.
        _selectedIds.clear();
      } else {
        _selectedIds.removeWhere((id) => !availableIds.contains(id));
      }
      _hasLoaded = true;
    } catch (_) {
      _hasError = true;
    }
    notifyListeners();
  }

  bool isSelected(String supplyId) => _selectedIds.contains(supplyId);

  void toggleItem(String supplyId) {
    if (_selectedIds.contains(supplyId)) {
      _selectedIds.remove(supplyId);
    } else {
      _selectedIds.add(supplyId);
    }
    unawaited(_notificationsRepository.playSound(BakerySound.doughPop));
    notifyListeners();
  }

  String buildShareText({required String header, required String locale}) {
    final source = _selectedIds.isEmpty
        ? _items
        : _items.where((i) => _selectedIds.contains(i.supplyId)).toList();
    final buffer = StringBuffer(header);
    for (final item in source) {
      final buyStr = QuantityFormat.decimal(
        item.suggestedBuyQty,
        locale: locale,
      );
      buffer.writeln();
      buffer.write('• ${item.supplyName}: ~$buyStr ${item.buyUnit}');
    }
    return buffer.toString();
  }

  Future<void> startBuyingSelected() async {
    final queue = _items
        .where((i) => _selectedIds.contains(i.supplyId))
        .map((i) => i.supplyId)
        .toList();
    if (queue.isEmpty) return;
    await navigationService.navigateToQuickPurchaseView(
      initialSupplyId: queue.first,
      queuedSupplyIds: queue,
    );
  }

  void goBack() => navigationService.back();

  @override
  void dispose() {
    _catalogSub?.cancel();
    super.dispose();
  }
}
