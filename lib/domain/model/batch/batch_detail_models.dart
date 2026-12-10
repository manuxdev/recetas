import 'package:recetas/domain/model/batch/batch_models.dart';

/// Tipo de cambio o percance registrado sobre una tanda (S29).
enum BatchEventKind {
  ingredientDelta,
  burnedLost,
  extraOvenMin,
  priceOverride,
  extraYield,
}

/// Evento o percance persistido para una tanda (S29).
class BatchEvent {
  const BatchEvent({
    required this.id,
    required this.kind,
    this.supplyId,
    this.supplyName,
    this.unit,
    required this.deltaValue,
    this.baseValue,
    required this.costDeltaCup,
    required this.unitsDelta,
    required this.createdAt,
  });

  final String id;
  final BatchEventKind kind;
  final String? supplyId;
  final String? supplyName;
  final String? unit;
  final double deltaValue;
  final double? baseValue;
  final int costDeltaCup;
  final int unitsDelta;
  final DateTime createdAt;
}

/// Borrador de un cambio o percance para guardar desde S29.
class BatchEventDraft {
  const BatchEventDraft({
    required this.kind,
    this.supplyId,
    this.supplyName,
    this.unit,
    required this.deltaValue,
    this.baseValue,
    required this.costDeltaCup,
    required this.unitsDelta,
  });

  final BatchEventKind kind;
  final String? supplyId;
  final String? supplyName;
  final String? unit;
  final double deltaValue;
  final double? baseValue;
  final int costDeltaCup;
  final int unitsDelta;
}

/// Tipo de movimiento asociado a una tanda en su línea de tiempo (S27).
enum BatchMovementKind { homeSale, settlement, delivery, loss }

/// Fila del historial de movimientos de una tanda (S27).
class BatchMovement {
  const BatchMovement({
    required this.id,
    this.saleGroupId,
    required this.kind,
    required this.title,
    required this.subtitle,
    this.amountCup,
    required this.units,
    required this.timestamp,
  });

  final String id;
  final String? saleGroupId;
  final BatchMovementKind kind;
  final String title;
  final String subtitle;
  final int? amountCup;
  final int units;
  final DateTime timestamp;
}

/// Detalle completo de una tanda horneada para S27 y S29.
class BatchDetail {
  const BatchDetail({
    required this.batch,
    required this.productDefaultPriceCup,
    required this.baseRecipeTotalCostCup,
    required this.baseExpectedUnits,
    required this.unitsInPlaces,
    required this.ingredients,
    required this.extraCosts,
    required this.events,
    required this.movements,
  });

  final Batch batch;
  final int productDefaultPriceCup;
  final int baseRecipeTotalCostCup;
  final int baseExpectedUnits;
  final int unitsInPlaces;
  final List<BatchIngredientLine> ingredients;
  final List<BatchExtraCost> extraCosts;
  final List<BatchEvent> events;
  final List<BatchMovement> movements;

  /// Costo por unidad según la receta base (sin percances ni cambios).
  int get baseUnitCostCup => baseExpectedUnits > 0
      ? (baseRecipeTotalCostCup / baseExpectedUnits).round()
      : 0;

  /// Costo real por unidad buena de esta tanda.
  int get realUnitCostCup => batch.unitCostCup;

  int get changesCount => events.length;
}
