import 'package:recetas/data/model/batch/quality_check_dto.dart';
import 'package:recetas/domain/model/batch/models.dart';

class BatchStageDto {
  const BatchStageDto({
    required this.index,
    required this.name,
    required this.temperatureNote,
    required this.minutes,
  });

  factory BatchStageDto.fromMap(Map<String, Object?> map) {
    return BatchStageDto(
      index: (map['stage_index']! as num).toInt(),
      name: map['name']! as String,
      temperatureNote: map['temperature_note']! as String,
      minutes: (map['minutes']! as num).toInt(),
    );
  }

  final int index;
  final String name;
  final String temperatureNote;
  final int minutes;

  BatchStage toDomain() {
    return BatchStage(
      index: index,
      name: name,
      temperatureNote: temperatureNote,
      minutes: minutes,
    );
  }
}

/// DTO completo de una tanda leída desde SQLite.
class BatchDto {
  const BatchDto({
    required this.id,
    required this.productId,
    required this.productName,
    required this.versionId,
    required this.versionCode,
    required this.versionTitle,
    required this.batchNumber,
    required this.multiplier,
    required this.expectedUnits,
    required this.statusRaw,
    required this.currentStageIndex,
    this.stageStartedAtMs,
    this.stageEndsAtMs,
    this.stagePausedAtMs,
    required this.startedAtMs,
    this.finishedBakingAtMs,
    this.completedAtMs,
    required this.ingredientsCostCup,
    required this.extrasCostCup,
    required this.totalCostCup,
    required this.stages,
    this.qualityCheck,
    required this.soldUnits,
    this.directSoldUnits = 0,
    required this.deliveredNetUnits,
    required this.homeLostUnits,
    required this.totalLostUnits,
    required this.revenueCup,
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
  final String statusRaw;
  final int currentStageIndex;
  final int? stageStartedAtMs;
  final int? stageEndsAtMs;
  final int? stagePausedAtMs;
  final int startedAtMs;
  final int? finishedBakingAtMs;
  final int? completedAtMs;
  final int ingredientsCostCup;
  final int extrasCostCup;
  final int totalCostCup;
  final List<BatchStageDto> stages;
  final QualityCheckDto? qualityCheck;
  final int soldUnits;
  final int directSoldUnits;
  final int deliveredNetUnits;
  final int homeLostUnits;
  final int totalLostUnits;
  final int revenueCup;

  Batch toDomain() {
    final status = switch (statusRaw) {
      'baking' => BatchStatus.baking,
      'pending_qc' => BatchStatus.pendingQc,
      _ => BatchStatus.completed,
    };

    return Batch(
      id: id,
      productId: productId,
      productName: productName,
      versionId: versionId,
      versionCode: versionCode,
      versionTitle: versionTitle,
      batchNumber: batchNumber,
      multiplier: multiplier,
      expectedUnits: expectedUnits,
      status: status,
      currentStageIndex: currentStageIndex,
      stageStartedAt: stageStartedAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(stageStartedAtMs!)
          : null,
      stageEndsAt: stageEndsAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(stageEndsAtMs!)
          : null,
      stagePausedAt: stagePausedAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(stagePausedAtMs!)
          : null,
      startedAt: DateTime.fromMillisecondsSinceEpoch(startedAtMs),
      finishedBakingAt: finishedBakingAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(finishedBakingAtMs!)
          : null,
      completedAt: completedAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(completedAtMs!)
          : null,
      ingredientsCostCup: ingredientsCostCup,
      extrasCostCup: extrasCostCup,
      totalCostCup: totalCostCup,
      stages: stages.map((e) => e.toDomain()).toList(),
      qualityCheck: qualityCheck?.toDomain(),
      soldUnits: soldUnits,
      directSoldUnits: directSoldUnits,
      deliveredNetUnits: deliveredNetUnits,
      homeLostUnits: homeLostUnits,
      totalLostUnits: totalLostUnits,
      revenueCup: revenueCup,
    );
  }
}
