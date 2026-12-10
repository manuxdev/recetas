import 'package:recetas/domain/model/catalog/product.dart';

/// Ingrediente de una versión de receta con el último precio del insumo.
class RecipeIngredient {
  const RecipeIngredient({
    required this.id,
    required this.supplyId,
    required this.supplyName,
    required this.buyUnit,
    this.conversionFactorToBuyUnit = 1.0,
    required this.quantity,
    required this.unit,
    required this.lastPriceCup,
  });

  final String id;
  final String supplyId;
  final String supplyName;
  final String buyUnit;
  final double conversionFactorToBuyUnit;
  final double quantity;
  final String unit;
  final int lastPriceCup;
}

/// Etapa de horneado definida en una versión o heredada de la última tanda.
class RecipeStage {
  const RecipeStage({
    required this.index,
    required this.name,
    required this.temperatureNote,
    required this.minutes,
  });

  final int index;
  final String name;
  final String temperatureNote;
  final int minutes;

  RecipeStage copyWith({
    int? index,
    String? name,
    String? temperatureNote,
    int? minutes,
  }) {
    return RecipeStage(
      index: index ?? this.index,
      name: name ?? this.name,
      temperatureNote: temperatureNote ?? this.temperatureNote,
      minutes: minutes ?? this.minutes,
    );
  }
}

/// Resumen de una versión de receta para selección en S21.
class RecipeVersionSummary {
  const RecipeVersionSummary({
    required this.id,
    required this.productId,
    required this.code,
    required this.title,
    required this.expectedYield,
    required this.isBest,
    required this.averageRating,
    required this.lastUnitCostCup,
    required this.batchCount,
    this.lastMissedNote,
  });

  final String id;
  final String productId;
  final String code;
  final String title;
  final int expectedYield;
  final bool isBest;
  final double averageRating;
  final int lastUnitCostCup;
  final int batchCount;
  final String? lastMissedNote;
}

/// Detalle completo de una versión para iniciar el flujo de horneado (S22/S23).
class RecipeVersionDetail {
  const RecipeVersionDetail({
    required this.product,
    required this.summary,
    required this.ingredients,
    required this.stages,
    required this.nextBatchNumber,
    this.previousBatchNumber,
    required this.inheritedStagesFromPreviousBatch,
  });

  final Product product;
  final RecipeVersionSummary summary;
  final List<RecipeIngredient> ingredients;
  final List<RecipeStage> stages;
  final int nextBatchNumber;
  final int? previousBatchNumber;
  final bool inheritedStagesFromPreviousBatch;
}

/// Resultado tipado al borrar una versión de receta.
enum DeleteRecipeVersionResult {
  /// Versión borrada (ingredientes/etapas en cascada).
  deleted,

  /// Hay tandas que usan esta versión.
  hasBatches,

  /// Es la única versión del producto; no se deja el producto sin receta.
  lastVersion,

  /// No existe esa versión.
  notFound,
}
