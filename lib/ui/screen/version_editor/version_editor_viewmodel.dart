import 'dart:math' as math;

import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/widgets/loading/loading.dart';
import 'package:recetas/ui/widgets/new_supply_sheet.dart';
import 'package:stacked/stacked.dart';

/// Fila editable de ingrediente dentro de S43 Editor de versión.
class EditableIngredientRow {
  const EditableIngredientRow({
    required this.rowId,
    required this.supply,
    required this.quantity,
    required this.unit,
    this.customConversions,
  });

  final String rowId;
  final Supply supply;
  final double quantity;
  final String unit;

  /// Equivalencias del insumo (1 unidad de compra = N unidades de receta).
  final Map<String, double>? customConversions;

  int get lineCostCup => SupplyCostMath.lineCostCup(
    quantity: quantity,
    recipeUnit: unit,
    buyUnit: supply.buyUnit,
    buyUnitPriceCup: supply.lastPriceCup,
    customConversions: customConversions,
  );

  EditableIngredientRow copyWith({
    double? quantity,
    String? unit,
    Map<String, double>? customConversions,
  }) {
    return EditableIngredientRow(
      rowId: rowId,
      supply: supply,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      customConversions: customConversions ?? this.customConversions,
    );
  }
}

/// ViewModel de S43 Editor de versión (ingredientes, rendimiento, etapas y clonado S26).
class VersionEditorViewModel extends BaseViewModel with NavigatorMixin {
  VersionEditorViewModel(this._catalogRepository);

  final CatalogRepository _catalogRepository;

  late String _productId;
  String? _baseVersionId;
  bool _isInitialVersion = false;

  Product? _product;
  List<Supply> _supplies = const [];
  RecipeVersionDetail? _baseDetail;
  int _existingVersionCount = 0;

  /// Equivalencias por insumo: recipeUnit → unitsPerBuyUnit.
  Map<String, Map<String, double>> _conversionsBySupply = const {};

  String _title = '';
  int _expectedYield = 20;
  List<EditableIngredientRow> _rows = const [];
  List<RecipeStage> _stages = const [];
  int _nextRowSeq = 0;
  bool _hasLoaded = false;
  bool _hasError = false;
  AppSaveStatus _saveStatus = AppSaveStatus.idle;

  Product? get product => _product;
  List<Supply> get supplies => _supplies;
  bool get isInitialVersion => _isInitialVersion;
  bool get willCreateNewVersion =>
      _baseDetail != null && _baseDetail!.summary.batchCount > 0;
  String get title => _title;
  int get expectedYield => _expectedYield;
  List<EditableIngredientRow> get rows => _rows;
  List<RecipeStage> get stages => _stages;
  bool get hasLoaded => _hasLoaded;
  @override
  bool get hasError => _hasError;
  AppSaveStatus get saveStatus => _saveStatus;

  String get headerCode {
    if (_baseDetail != null && !willCreateNewVersion) {
      return _baseDetail!.summary.code;
    }
    return 'v${_existingVersionCount + 1}';
  }

  int get liveIngredientsCostCup {
    var total = 0;
    for (final row in _rows) {
      total += row.lineCostCup;
    }
    return total;
  }

  int get liveBatchCostCup => _rows.isEmpty ? 0 : liveIngredientsCostCup + 210;

  int get liveUnitCostCup =>
      _expectedYield > 0 ? (liveBatchCostCup / _expectedYield).round() : 0;

  Future<void> init({
    required String productId,
    String? baseVersionId,
    bool isInitialVersion = false,
    required String defaultStageName,
    required String defaultStageTemp,
  }) async {
    _productId = productId;
    _baseVersionId = baseVersionId;
    _isInitialVersion = isInitialVersion;
    await load(
      defaultStageName: defaultStageName,
      defaultStageTemp: defaultStageTemp,
    );
  }

  Future<void> load({
    required String defaultStageName,
    required String defaultStageTemp,
  }) async {
    _hasError = false;
    try {
      final results = await runBusyFuture(
        Future.wait([
          _catalogRepository.getProductById(_productId),
          _catalogRepository.getAllSupplies(),
          _catalogRepository.getVersionsForProduct(_productId),
          if (_baseVersionId != null)
            _catalogRepository.getVersionDetail(_baseVersionId!)
          else
            Future<RecipeVersionDetail?>.value(null),
        ]),
      );

      _product = results[0] as Product?;
      _supplies = results[1] as List<Supply>;
      final versions = results[2] as List<RecipeVersionSummary>;
      _existingVersionCount = versions.length;
      _baseDetail = results[3] as RecipeVersionDetail?;

      final supplyMap = {for (final s in _supplies) s.id: s};
      _conversionsBySupply = await _loadConversionsMap(
        _supplies.map((s) => s.id).toList(),
      );

      if (_baseDetail != null) {
        _title = willCreateNewVersion ? '' : _baseDetail!.summary.title;
        _expectedYield = _baseDetail!.summary.expectedYield;
        _rows = [
          for (final ing in _baseDetail!.ingredients)
            if (supplyMap[ing.supplyId] != null)
              EditableIngredientRow(
                rowId: 'row_${_nextRowSeq++}',
                supply: supplyMap[ing.supplyId]!,
                quantity: ing.quantity,
                unit: ing.unit,
                customConversions: _conversionsBySupply[ing.supplyId],
              ),
        ];
        _stages = _baseDetail!.stages.isNotEmpty
            ? List<RecipeStage>.from(_baseDetail!.stages)
            : [
                RecipeStage(
                  index: 1,
                  name: defaultStageName,
                  temperatureNote: defaultStageTemp,
                  minutes: 20,
                ),
              ];
      } else {
        _title = '';
        _expectedYield = 20;
        _rows = _supplies.isEmpty
            ? const []
            : [
                EditableIngredientRow(
                  rowId: 'row_${_nextRowSeq++}',
                  supply: _supplies.first,
                  quantity: 1.0,
                  unit: _supplies.first.buyUnit,
                  customConversions:
                      _conversionsBySupply[_supplies.first.id],
                ),
              ];
        _stages = [
          RecipeStage(
            index: 1,
            name: defaultStageName,
            temperatureNote: defaultStageTemp,
            minutes: 20,
          ),
        ];
      }

      _hasLoaded = true;
      notifyListeners();
    } catch (_) {
      _hasError = true;
      notifyListeners();
    }
  }

  void setTitle(String next) {
    _title = next;
    _saveStatus = AppSaveStatus.idle;
  }

  void setExpectedYield(int next) {
    _expectedYield = next.clamp(1, 9999);
    _saveStatus = AppSaveStatus.idle;
    notifyListeners();
  }

  void updateRowQuantity(String rowId, double quantity) {
    _rows = [
      for (final row in _rows)
        if (row.rowId == rowId)
          row.copyWith(quantity: math.max(0.01, quantity))
        else
          row,
    ];
    _saveStatus = AppSaveStatus.idle;
    notifyListeners();
  }

  void cycleRowUnit(String rowId) {
    const units = UnitConverter.recipeUnits;
    _rows = [
      for (final row in _rows)
        if (row.rowId == rowId)
          row.copyWith(
            unit: units[(units.indexOf(row.unit) + 1) % units.length],
          )
        else
          row,
    ];
    _saveStatus = AppSaveStatus.idle;
    notifyListeners();
  }

  (EditableIngredientRow, int)? removeRow(String rowId) {
    final idx = _rows.indexWhere((r) => r.rowId == rowId);
    if (idx < 0) return null;
    final removed = _rows[idx];
    final next = List<EditableIngredientRow>.from(_rows)..removeAt(idx);
    _rows = next;
    _saveStatus = AppSaveStatus.idle;
    notifyListeners();
    return (removed, idx);
  }

  void restoreRow(EditableIngredientRow row, int index) {
    final next = List<EditableIngredientRow>.from(_rows);
    final safeIdx = index.clamp(0, next.length);
    next.insert(safeIdx, row);
    _rows = next;
    notifyListeners();
  }

  void addSupplyIngredient(Supply supply) {
    _rows = [
      ..._rows,
      EditableIngredientRow(
        rowId: 'row_${_nextRowSeq++}',
        supply: supply,
        quantity: 1.0,
        unit: supply.buyUnit,
        customConversions: _conversionsBySupply[supply.id],
      ),
    ];
    _saveStatus = AppSaveStatus.idle;
    notifyListeners();
  }

  Future<Supply> createAndAddSupply(NewSupplyInput input) async {
    final created = await _catalogRepository.createSupply(
      name: input.name,
      buyUnit: input.buyUnit,
      initialPriceCup: input.initialPriceCup,
    );
    _supplies = [..._supplies, created]
      ..sort((a, b) => a.name.compareTo(b.name));
    _conversionsBySupply = {
      ..._conversionsBySupply,
      created.id: const {},
    };
    addSupplyIngredient(created);
    return created;
  }

  /// Carga equivalencias ligeras (sin el detalle completo del insumo).
  Future<Map<String, Map<String, double>>> _loadConversionsMap(
    List<String> supplyIds,
  ) {
    return _catalogRepository.getConversionsBySupplyIds(supplyIds);
  }

  void adjustStageMinutes(int stageIndex, int delta) {
    if (stageIndex < 0 || stageIndex >= _stages.length) return;
    final next = List<RecipeStage>.from(_stages);
    final cur = next[stageIndex];
    next[stageIndex] = cur.copyWith(
      minutes: (cur.minutes + delta).clamp(1, 240),
    );
    _stages = next;
    _saveStatus = AppSaveStatus.idle;
    notifyListeners();
  }

  void updateStageInfo(
    int stageIndex, {
    required String name,
    required String temperatureNote,
  }) {
    if (stageIndex < 0 || stageIndex >= _stages.length) return;
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final next = List<RecipeStage>.from(_stages);
    next[stageIndex] = next[stageIndex].copyWith(
      name: trimmed,
      temperatureNote: temperatureNote.trim(),
    );
    _stages = next;
    notifyListeners();
  }

  void removeStage(int stageIndex) {
    if (_stages.length <= 1 || stageIndex < 0 || stageIndex >= _stages.length) {
      return;
    }
    final next = List<RecipeStage>.from(_stages)..removeAt(stageIndex);
    _stages = [
      for (var i = 0; i < next.length; i++) next[i].copyWith(index: i + 1),
    ];
    notifyListeners();
  }

  void addStage({required String name, required String temperatureNote}) {
    final nextIndex = _stages.length + 1;
    _stages = [
      ..._stages,
      RecipeStage(
        index: nextIndex,
        name: name,
        temperatureNote: temperatureNote,
        minutes: 15,
      ),
    ];
    notifyListeners();
  }

  Future<bool> saveRecipe({required String fallbackTitle}) async {
    if (_rows.isEmpty) {
      _saveStatus = AppSaveStatus.error;
      notifyListeners();
      return false;
    }
    _saveStatus = AppSaveStatus.saving;
    notifyListeners();
    try {
      final resolvedTitle = _title.trim().isNotEmpty
          ? _title.trim()
          : fallbackTitle;
      final saved = await _catalogRepository.saveRecipeVersion(
        RecipeVersionDraft(
          baseVersionId: _baseVersionId,
          productId: _productId,
          title: resolvedTitle,
          expectedYield: _expectedYield,
          ingredients: [
            for (final r in _rows)
              DraftVersionIngredient(
                supplyId: r.supply.id,
                quantity: r.quantity,
                unit: r.unit,
              ),
          ],
          stages: _stages,
        ),
      );
      _saveStatus = AppSaveStatus.done;
      notifyListeners();
      await navigationService.replaceWithRecipeReadyView(versionId: saved.id);
      return true;
    } catch (_) {
      _saveStatus = AppSaveStatus.error;
      notifyListeners();
      return false;
    }
  }

  void goBack() => navigationService.back();
}
