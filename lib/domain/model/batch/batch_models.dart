import 'package:recetas/domain/model/catalog/models.dart';

/// Estado del ciclo de vida de una tanda horneada.
enum BatchStatus { baking, pendingQc, completed }

/// Resultado tipado al borrar una tanda sin movimientos.
enum DeleteBatchResult {
  /// Tanda borrada (con reposición de almacén si aún estaba horneándose).
  deleted,

  /// Tiene ventas, entregas o pérdidas; no se puede borrar.
  hasMovements,

  /// No existe esa tanda.
  notFound,
}

/// Ingrediente congelado con el precio usado en una tanda específica.
class BatchIngredientLine {
  const BatchIngredientLine({
    required this.id,
    this.supplyId,
    required this.supplyName,
    required this.quantity,
    required this.unit,
    String? buyUnit,
    this.conversionFactorToBuyUnit = 1.0,
    required this.frozenUnitPriceCup,
    required this.lineCostCup,
  }) : buyUnit = buyUnit ?? unit;

  final String id;
  final String? supplyId;
  final String supplyName;
  final double quantity;
  final String unit;
  final String buyUnit;
  final double conversionFactorToBuyUnit;
  final int frozenUnitPriceCup;
  final int lineCostCup;

  double get quantityInBuyUnit => quantity * conversionFactorToBuyUnit;
}

/// Gasto extra asociado a una tanda (Gas, Luz, Bolsas, Transporte u otro).
class BatchExtraCost {
  const BatchExtraCost({
    required this.id,
    required this.label,
    required this.amountCup,
  });

  final String id;
  final String label;
  final int amountCup;
}

/// Etapa de horneado ejecutada o en curso dentro de una tanda.
class BatchStage {
  const BatchStage({
    required this.index,
    required this.name,
    required this.temperatureNote,
    required this.minutes,
  });

  final int index;
  final String name;
  final String temperatureNote;
  final int minutes;

  RecipeStage toRecipeStage() {
    return RecipeStage(
      index: index,
      name: name,
      temperatureNote: temperatureNote,
      minutes: minutes,
    );
  }
}

/// Control de calidad registrado al finalizar el horneado (S25).
class QualityCheck {
  const QualityCheck({
    required this.goodUnits,
    required this.defectiveUnits,
    required this.rating,
    required this.likedTags,
    required this.missedTags,
    this.nextChangeNote,
    this.voiceNoteDurationSec,
    this.voiceNotePath,
    this.voiceBars = const [],
    this.hasPhoto = false,
    this.photoPath,
    required this.createdAt,
  });

  final int goodUnits;
  final int defectiveUnits;
  final int rating;
  final List<String> likedTags;
  final List<String> missedTags;
  final String? nextChangeNote;
  final int? voiceNoteDurationSec;
  final String? voiceNotePath;
  final List<int> voiceBars;
  final bool hasPhoto;
  final String? photoPath;
  final DateTime createdAt;

  int get totalMade => goodUnits + defectiveUnits;
}

/// Entidad completa de una tanda horneada con métricas de costo, stock y ganancia.
class Batch {
  const Batch({
    required this.id,
    required this.productId,
    required this.productName,
    required this.versionId,
    required this.versionCode,
    required this.versionTitle,
    required this.batchNumber,
    required this.multiplier,
    required this.expectedUnits,
    required this.status,
    required this.currentStageIndex,
    this.stageStartedAt,
    this.stageEndsAt,
    this.stagePausedAt,
    required this.startedAt,
    this.finishedBakingAt,
    this.completedAt,
    required this.ingredientsCostCup,
    required this.extrasCostCup,
    required this.totalCostCup,
    this.stages = const [],
    this.qualityCheck,
    this.soldUnits = 0,
    this.directSoldUnits = 0,
    this.deliveredNetUnits = 0,
    this.homeLostUnits = 0,
    this.totalLostUnits = 0,
    this.revenueCup = 0,
  });

  final String id;
  final String productId;
  final String productName;
  final String versionId;
  final String versionCode;
  final String versionTitle;
  final int batchNumber;
  final double multiplier;
  final int expectedUnits;
  final BatchStatus status;
  final int currentStageIndex;
  final DateTime? stageStartedAt;
  final DateTime? stageEndsAt;

  /// Momento en que se pausó el horno; mientras no sea nulo el tiempo no corre.
  final DateTime? stagePausedAt;
  final DateTime startedAt;
  final DateTime? finishedBakingAt;
  final DateTime? completedAt;
  final int ingredientsCostCup;
  final int extrasCostCup;
  final int totalCostCup;
  final List<BatchStage> stages;
  final QualityCheck? qualityCheck;

  // Agregados derivados de ventas, entregas y pérdidas asociadas a la tanda.
  final int soldUnits;
  final int directSoldUnits;
  final int deliveredNetUnits;
  final int homeLostUnits;
  final int totalLostUnits;
  final int revenueCup;

  int get goodUnits => qualityCheck?.goodUnits ?? expectedUnits;

  int get unitCostCup => BatchCostMath.unitCostCup(
    totalCostCup: totalCostCup,
    goodUnits: goodUnits,
  );

  int get availableAtHome {
    if (status != BatchStatus.completed) return 0;
    final rem = goodUnits - directSoldUnits - deliveredNetUnits - homeLostUnits;
    return rem < 0 ? 0 : rem;
  }

  int get realizedProfitCup {
    final costSoldAndLost = BatchCostMath.proportionalCostCup(
      units: soldUnits + totalLostUnits,
      totalCostCup: totalCostCup,
      goodUnits: goodUnits,
    );
    return revenueCup - costSoldAndLost;
  }

  bool get isPaused => status == BatchStatus.baking && stagePausedAt != null;

  /// Tiempo que falta de la etapa; congelado mientras está en pausa.
  Duration? stageRemaining(DateTime now) {
    final ends = stageEndsAt;
    if (ends == null) return null;
    final diff = ends.difference(stagePausedAt ?? now);
    return diff.isNegative ? Duration.zero : diff;
  }

  BatchStage? get currentStage {
    if (stages.isEmpty) return null;
    final safeIdx = currentStageIndex.clamp(0, stages.length - 1);
    return stages[safeIdx];
  }

  String get shortLabel => '$productName · $versionCode · T$batchNumber';

  String fullLabel(String batchWord) =>
      '$productName · $versionCode · $batchWord $batchNumber';
}
