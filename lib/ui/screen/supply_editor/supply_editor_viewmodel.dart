import 'package:flutter/material.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:stacked/stacked.dart';

/// Línea editable de equivalencia (1 unidad de compra = N unidades de receta).
class EditableSupplyConversion {
  const EditableSupplyConversion({
    required this.recipeUnit,
    required this.unitsPerBuyUnit,
  });

  final String recipeUnit;
  final double unitsPerBuyUnit;

  EditableSupplyConversion copyWith({
    String? recipeUnit,
    double? unitsPerBuyUnit,
  }) {
    return EditableSupplyConversion(
      recipeUnit: recipeUnit ?? this.recipeUnit,
      unitsPerBuyUnit: unitsPerBuyUnit ?? this.unitsPerBuyUnit,
    );
  }
}

/// ViewModel de S52 (Nuevo / editar insumo) con unidad de compra, precio y equivalencias.
class SupplyEditorViewModel extends BaseViewModel with NavigatorMixin {
  SupplyEditorViewModel(this._catalogRepository);

  final CatalogRepository _catalogRepository;

  /// Unidades de compra admitidas en S52.
  static const List<String> buyUnits = UnitConverter.buyUnits;

  final TextEditingController nameController = TextEditingController();

  String? _editingSupplyId;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _nameError;
  String _buyUnit = 'lb';
  int _priceCup = 500;
  int _usdRate = 980;
  List<EditableSupplyConversion> _conversions = const [];

  bool get isEditing => _editingSupplyId != null;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get nameError => _nameError;
  String get buyUnit => _buyUnit;
  int get priceCup => _priceCup;
  int get usdRate => _usdRate;
  List<EditableSupplyConversion> get conversions => _conversions;

  /// Costos estimados por unidad de receta (custom + g/ml/oz de tabla).
  List<({String recipeUnit, int costCup})> get exampleUnitCosts {
    final out = <({String recipeUnit, int costCup})>[];
    final seen = <String>{};

    for (final conv in _conversions) {
      if (conv.unitsPerBuyUnit <= 0) continue;
      seen.add(conv.recipeUnit);
      out.add((
        recipeUnit: conv.recipeUnit,
        costCup: (_priceCup / conv.unitsPerBuyUnit).round(),
      ));
    }

    // Pistas con tabla estándar cuando falta equivalencia custom.
    for (final unit in const ['g', 'ml', 'oz']) {
      if (seen.contains(unit) || unit == _buyUnit) continue;
      final factor = UnitConverter.toBuyUnitFactor(
        recipeUnit: unit,
        buyUnit: _buyUnit,
      );
      // factor == 1.0 con unidades distintas ⇒ par desconocido.
      if (factor == 1.0) continue;
      out.add((
        recipeUnit: unit,
        costCup: (_priceCup * factor).round(),
      ));
    }
    return out;
  }

  Future<void> init(String? supplyId) async {
    _editingSupplyId = supplyId;
    _isLoading = true;
    notifyListeners();

    final rate = await _catalogRepository.getLatestUsdRate();
    _usdRate = rate?.rateCupPerUsd ?? 980;

    if (supplyId != null) {
      final detail = await _catalogRepository.getSupplyDetail(supplyId);
      if (detail != null) {
        nameController.text = detail.supply.name;
        _buyUnit = detail.supply.buyUnit;
        _priceCup = detail.supply.lastPriceCup;
        _conversions = detail.conversions
            .map(
              (c) => EditableSupplyConversion(
                recipeUnit: c.recipeUnit,
                unitsPerBuyUnit: c.unitsPerBuyUnit,
              ),
            )
            .toList();
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  void clearNameError() {
    if (_nameError == null) return;
    _nameError = null;
    notifyListeners();
  }

  void setBuyUnit(String nextUnit) {
    if (_buyUnit == nextUnit) return;
    _buyUnit = nextUnit;
    notifyListeners();
  }

  void setPriceCup(int next) {
    _priceCup = next < 0 ? 0 : next;
    notifyListeners();
  }

  void addConversion() {
    final used = _conversions.map((c) => c.recipeUnit).toSet();
    final nextUnit = UnitConverter.recipeUnits.firstWhere(
      (u) => u != _buyUnit && !used.contains(u),
      orElse: () => _buyUnit == 'taza' ? 'g' : 'taza',
    );
    final defaultQty = nextUnit == 'g' ? 454.0 : 3.5;
    _conversions = [
      ..._conversions,
      EditableSupplyConversion(
        recipeUnit: nextUnit,
        unitsPerBuyUnit: defaultQty,
      ),
    ];
    notifyListeners();
  }

  void removeConversion(int index) {
    if (index < 0 || index >= _conversions.length) return;
    final copy = List<EditableSupplyConversion>.from(_conversions);
    copy.removeAt(index);
    _conversions = copy;
    notifyListeners();
  }

  void adjustConversionQty(int index, double delta) {
    if (index < 0 || index >= _conversions.length) return;
    final current = _conversions[index];
    final next = ((current.unitsPerBuyUnit + delta) * 100).round() / 100.0;
    setConversionQty(index, next < 0.25 ? 0.25 : next);
  }

  void setConversionQty(int index, double qty) {
    if (index < 0 || index >= _conversions.length) return;
    final clamped = qty <= 0 ? 0.25 : qty;
    final copy = List<EditableSupplyConversion>.from(_conversions);
    copy[index] = copy[index].copyWith(unitsPerBuyUnit: clamped);
    _conversions = copy;
    notifyListeners();
  }

  void cycleRecipeUnit(int index) {
    if (index < 0 || index >= _conversions.length) return;
    final currentUnit = _conversions[index].recipeUnit;
    final currentIdx = UnitConverter.recipeUnits.indexOf(currentUnit);
    final nextIdx = (currentIdx + 1) % UnitConverter.recipeUnits.length;
    final nextUnit = UnitConverter.recipeUnits[nextIdx];
    final copy = List<EditableSupplyConversion>.from(_conversions);
    copy[index] = copy[index].copyWith(recipeUnit: nextUnit);
    _conversions = copy;
    notifyListeners();
  }

  Future<bool> save({required String emptyNameError}) async {
    final trimmed = nameController.text.trim();
    if (trimmed.isEmpty) {
      _nameError = emptyNameError;
      notifyListeners();
      return false;
    }

    _isSaving = true;
    notifyListeners();
    try {
      await _catalogRepository.saveSupply(
        SupplyDraft(
          id: _editingSupplyId,
          name: trimmed,
          buyUnit: _buyUnit,
          priceCup: _priceCup,
          conversions: _conversions
              .where((c) => c.unitsPerBuyUnit > 0)
              .map(
                (c) => SupplyConversionDraft(
                  recipeUnit: c.recipeUnit,
                  unitsPerBuyUnit: c.unitsPerBuyUnit,
                ),
              )
              .toList(),
        ),
      );
      navigationService.back();
      return true;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void close() {
    navigationService.back();
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }
}
