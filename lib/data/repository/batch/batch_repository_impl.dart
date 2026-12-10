import 'dart:async';

import 'package:recetas/data/datasource/batch/datasources.dart';
import 'package:recetas/data/model/batch/models.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';

/// Implementación del repositorio de tandas con notificación reactiva síncrona.
class BatchRepositoryImpl implements BatchRepository {
  BatchRepositoryImpl(this._datasource);

  final BatchDt _datasource;
  final StreamController<void> _changesController =
      StreamController<void>.broadcast(sync: true);

  @override
  Stream<void> get watchChanges => _changesController.stream;

  void _notifyChanged() {
    if (!_changesController.isClosed) {
      _changesController.add(null);
    }
  }

  @override
  Future<Batch?> getActiveOvenBatch() async {
    final dto = await _datasource.fetchActiveOvenBatch();
    return dto?.toDomain();
  }

  @override
  Future<List<Batch>> getAllBatches() async {
    final dtos = await _datasource.fetchAllBatches();
    return dtos.map((e) => e.toDomain()).toList();
  }

  @override
  Future<Batch?> getBatchById(String id) async {
    final dto = await _datasource.fetchBatchById(id);
    return dto?.toDomain();
  }

  @override
  Future<int> getActionableCount() => _datasource.fetchActionableCount();

  @override
  Future<Batch> startBakingBatch(NewBatchDraft draft) async {
    final dto = await _datasource.insertBakingBatch(draft);
    _notifyChanged();
    return dto.toDomain();
  }

  @override
  Future<Batch> recordCompletedBatch(
    NewBatchDraft draft, {
    required int goodUnits,
    int defectiveUnits = 0,
  }) async {
    final dto = await _datasource.insertCompletedBatch(
      draft,
      goodUnits: goodUnits,
      defectiveUnits: defectiveUnits,
    );
    _notifyChanged();
    return dto.toDomain();
  }

  @override
  Future<Batch?> addMinutesToCurrentStage(
    String batchId,
    int extraMinutes,
  ) async {
    final dto = await _datasource.addMinutesToCurrentStage(
      batchId,
      extraMinutes,
    );
    _notifyChanged();
    return dto?.toDomain();
  }

  @override
  Future<bool> cancelBakingBatch(String batchId) async {
    final cancelled = await _datasource.cancelBakingBatch(batchId);
    if (cancelled) _notifyChanged();
    return cancelled;
  }

  @override
  Future<DeleteBatchResult> deleteBatchIfUnused(String batchId) async {
    final result = await _datasource.deleteBatchIfUnused(batchId);
    if (result == DeleteBatchResult.deleted) {
      _notifyChanged();
    }
    return result;
  }

  @override
  Future<Batch?> pauseCurrentStage(String batchId) async {
    final dto = await _datasource.pauseCurrentStage(batchId);
    _notifyChanged();
    return dto?.toDomain();
  }

  @override
  Future<Batch?> resumeCurrentStage(String batchId) async {
    final dto = await _datasource.resumeCurrentStage(batchId);
    _notifyChanged();
    return dto?.toDomain();
  }

  @override
  Future<Batch?> healStageEndsAtIfNeeded(String batchId) async {
    final result = await _datasource.healStageEndsAtIfNeeded(batchId);
    final dto = result.batch;
    if (dto == null) return null;
    if (result.changed) _notifyChanged();
    return dto.toDomain();
  }

  @override
  Future<Batch?> completeCurrentStage(
    String batchId, {
    bool force = false,
  }) async {
    final dto = await _datasource.completeCurrentStage(batchId, force: force);
    _notifyChanged();
    return dto?.toDomain();
  }

  @override
  Future<Batch?> saveQualityCheck({
    required String batchId,
    required QualityCheck check,
  }) async {
    final dto = await _datasource.upsertQualityCheck(
      QualityCheckDto.fromDomain(batchId: batchId, check: check),
    );
    _notifyChanged();
    return dto?.toDomain();
  }

  @override
  Future<BatchDetail?> getBatchDetail(String batchId) async {
    final dto = await _datasource.fetchBatchDetail(batchId);
    return dto?.toDomain();
  }

  @override
  Future<BatchDetail?> saveBatchEvents({
    required String batchId,
    required List<BatchEventDraft> events,
  }) async {
    final dto = await _datasource.replaceBatchEvents(
      batchId: batchId,
      events: events.map(BatchEventDraftDto.fromDomain).toList(),
    );
    _notifyChanged();
    return dto?.toDomain();
  }

  @override
  Future<BatchDetail?> recalculateBatchCost(String batchId) async {
    final dto = await _datasource.recalculateBatchCost(batchId);
    if (dto != null) _notifyChanged();
    return dto?.toDomain();
  }

  @override
  void dispose() {
    _changesController.close();
  }
}
