import 'package:recetas/domain/model/batch/models.dart';

/// Contrato de dominio para gestionar tandas horneadas, temporizador y control de calidad.
abstract class BatchRepository {
  /// Emite una señal cada vez que cambia una tanda (creación, etapa o control).
  Stream<void> get watchChanges;

  Future<Batch?> getActiveOvenBatch();

  Future<List<Batch>> getAllBatches();

  Future<Batch?> getBatchById(String id);

  /// Cantidad de tandas en el horno o pendientes de control de calidad (badge S20).
  Future<int> getActionableCount();

  Future<Batch> startBakingBatch(NewBatchDraft draft);

  /// Registra una tanda ya hecha fuera de la app: costo, almacén y unidades vendibles.
  Future<Batch> recordCompletedBatch(
    NewBatchDraft draft, {
    required int goodUnits,
    int defectiveUnits = 0,
  });

  Future<Batch?> addMinutesToCurrentStage(String batchId, int extraMinutes);

  /// Cancela una tanda que sigue en el horno: la borra y repone el almacén.
  /// Devuelve `false` si ya no estaba horneándose.
  Future<bool> cancelBakingBatch(String batchId);

  /// Borra una tanda sin ventas/entregas/pérdidas.
  /// Si sigue `baking`, repone almacén como [cancelBakingBatch];
  /// si ya terminó, solo elimina el registro (sin reponer insumos).
  Future<DeleteBatchResult> deleteBatchIfUnused(String batchId);

  /// Pausa el tiempo de cocción de la etapa en curso.
  Future<Batch?> pauseCurrentStage(String batchId);

  /// Reanuda la etapa pausada desde el tiempo que le quedaba.
  Future<Batch?> resumeCurrentStage(String batchId);

  /// Repara el fin de etapa si al iniciar quedó en 0 / pasado.
  Future<Batch?> healStageEndsAtIfNeeded(String batchId);

  /// [force] = true para «Terminar ya»; si no, no cierra etapas que aún no vencieron.
  Future<Batch?> completeCurrentStage(String batchId, {bool force = false});

  Future<Batch?> saveQualityCheck({
    required String batchId,
    required QualityCheck check,
  });

  Future<BatchDetail?> getBatchDetail(String batchId);

  Future<BatchDetail?> saveBatchEvents({
    required String batchId,
    required List<BatchEventDraft> events,
  });

  /// Recalcula costos congelados de la tanda con conversiones correctas
  /// (arregla tandas infladas por g/ml cobrados como lb/L). Conserva ventas.
  Future<BatchDetail?> recalculateBatchCost(String batchId);

  void dispose();
}
