import 'package:recetas/data/model/batch/models.dart';
import 'package:recetas/domain/model/batch/models.dart';

/// Contrato de acceso local a tandas, temporizador de horno y control de calidad.
abstract class BatchDt {
  Future<BatchDto?> fetchActiveOvenBatch();

  Future<List<BatchDto>> fetchAllBatches();

  Future<BatchDto?> fetchBatchById(String id);

  Future<int> fetchActionableCount();

  Future<BatchDto> insertBakingBatch(NewBatchDraft draft);

  /// Tanda ya terminada («Ya lo hice»): completed + QC + descuento de almacén.
  Future<BatchDto> insertCompletedBatch(
    NewBatchDraft draft, {
    required int goodUnits,
    int defectiveUnits = 0,
  });

  Future<BatchDto?> addMinutesToCurrentStage(String batchId, int extraMinutes);

  /// Borra una tanda en horno y devuelve al almacén lo que había descontado.
  Future<bool> cancelBakingBatch(String batchId);

  /// Borra tanda sin sales/deliveries/losses; repone stock solo si sigue baking.
  Future<DeleteBatchResult> deleteBatchIfUnused(String batchId);

  /// Congela la etapa en curso guardando [stage_paused_at].
  Future<BatchDto?> pauseCurrentStage(String batchId);

  /// Reanuda corriendo inicio y fin de la etapa lo que duró la pausa.
  Future<BatchDto?> resumeCurrentStage(String batchId);

  /// Repara [stage_ends_at] si quedó en el pasado al iniciar (evita «¡Listo!» al meter).
  /// Devuelve el DTO y si hubo escritura real.
  Future<({BatchDto? batch, bool changed})> healStageEndsAtIfNeeded(
    String batchId,
  );

  Future<BatchDto?> completeCurrentStage(String batchId, {bool force = false});

  Future<BatchDto?> upsertQualityCheck(QualityCheckDto dto);

  Future<BatchDetailDto?> fetchBatchDetail(String batchId);

  Future<BatchDetailDto?> replaceBatchEvents({
    required String batchId,
    required List<BatchEventDraftDto> events,
  });

  /// Reescribe line_cost e ingredients/total con [SupplyCostMath].
  Future<BatchDetailDto?> recalculateBatchCost(String batchId);
}
