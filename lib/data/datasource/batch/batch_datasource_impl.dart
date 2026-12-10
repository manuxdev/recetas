import 'package:recetas/data/datasource/batch/batch_datasource.dart';
import 'package:recetas/data/datasource/local/datasources.dart';
import 'package:recetas/data/model/batch/models.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:sqflite/sqflite.dart';

/// Implementación SQLite de [BatchDt].
class BatchImplDt implements BatchDt {
  BatchImplDt(this._database);

  final LocalDatabaseDt _database;

  @override
  Future<BatchDto?> fetchActiveOvenBatch() async {
    final rows = await _database.db.query(
      'batches',
      columns: ['id'],
      where: 'status = ?',
      whereArgs: ['baking'],
      orderBy: 'started_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return fetchBatchById(rows.first['id']! as String);
  }

  @override
  Future<List<BatchDto>> fetchAllBatches() async {
    final rows = await _database.db.query(
      'batches',
      columns: ['id'],
      orderBy: 'started_at DESC',
    );
    final result = <BatchDto>[];
    for (final row in rows) {
      final dto = await fetchBatchById(row['id']! as String);
      if (dto != null) result.add(dto);
    }
    return result;
  }

  @override
  Future<int> fetchActionableCount() async {
    final rows = await _database.db.rawQuery(
      "SELECT COUNT(*) AS cnt FROM batches WHERE status IN ('baking', 'pending_qc')",
    );
    return (rows.first['cnt']! as num).toInt();
  }

  @override
  Future<BatchDto?> fetchBatchById(String id) async {
    final db = _database.db;
    final rows = await db.rawQuery(
      '''
      SELECT
        b.*,
        p.name AS product_name,
        rv.code AS version_code,
        rv.title AS version_title
      FROM batches b
      INNER JOIN products p ON p.id = b.product_id
      INNER JOIN recipe_versions rv ON rv.id = b.version_id
      WHERE b.id = ?
      LIMIT 1
      ''',
      [id],
    );
    if (rows.isEmpty) return null;
    final row = rows.first;

    final stageRows = await db.query(
      'batch_stages',
      where: 'batch_id = ?',
      whereArgs: [id],
      orderBy: 'stage_index ASC',
    );
    final stages = stageRows.map(BatchStageDto.fromMap).toList();

    final qcRows = await db.query(
      'quality_checks',
      where: 'batch_id = ?',
      whereArgs: [id],
      limit: 1,
    );
    final qc = qcRows.isNotEmpty ? QualityCheckDto.fromMap(qcRows.first) : null;

    // Ventas directas y entregas para esa tanda
    final salesAgg = await db.rawQuery(
      '''
      SELECT
        COALESCE(SUM(units_sold), 0) AS units,
        COALESCE(SUM(total_amount_cup), 0) AS revenue
      FROM sales
      WHERE batch_id = ?
      ''',
      [id],
    );
    final directSold = (salesAgg.first['units']! as num).toInt();
    final directRevenue = (salesAgg.first['revenue']! as num).toInt();

    final delivAgg = await db.rawQuery(
      'SELECT COALESCE(SUM(units_delivered), 0) AS units FROM deliveries WHERE batch_id = ?',
      [id],
    );
    final deliveredTotal = (delivAgg.first['units']! as num).toInt();

    final settleAgg = await db.rawQuery(
      '''
      SELECT
        COALESCE(SUM(s.units_sold), 0) AS sold_units,
        COALESCE(SUM(s.units_lost), 0) AS lost_units,
        COALESCE(SUM(s.units_returned), 0) AS returned_units,
        COALESCE(SUM(s.expected_amount_cup), 0) AS expected_rev
      FROM settlements s
      INNER JOIN deliveries d ON d.id = s.delivery_id
      WHERE d.batch_id = ?
      ''',
      [id],
    );
    final settledSold = (settleAgg.first['sold_units']! as num).toInt();
    final settledLost = (settleAgg.first['lost_units']! as num).toInt();
    final settledReturned = (settleAgg.first['returned_units']! as num).toInt();
    final settledRevenue = (settleAgg.first['expected_rev']! as num).toInt();

    final lossRows = await db.rawQuery(
      '''
      SELECT
        COALESCE(SUM(CASE WHEN selling_point_id IS NULL THEN units_lost ELSE 0 END), 0) AS home_lost
      FROM losses
      WHERE batch_id = ?
      ''',
      [id],
    );
    final homeLost = (lossRows.first['home_lost']! as num).toInt();
    // Las pérdidas en lugares ya se contabilizan en settlements.units_lost.
    final allLost = homeLost;

    return BatchDto(
      id: row['id']! as String,
      productId: row['product_id']! as String,
      productName: row['product_name']! as String,
      versionId: row['version_id']! as String,
      versionCode: row['version_code']! as String,
      versionTitle: row['version_title']! as String,
      batchNumber: (row['batch_number']! as num).toInt(),
      multiplier: (row['multiplier']! as num).toDouble(),
      expectedUnits: (row['expected_units']! as num).toInt(),
      statusRaw: row['status']! as String,
      currentStageIndex: (row['current_stage_index']! as num).toInt(),
      stageStartedAtMs: (row['stage_started_at'] as num?)?.toInt(),
      stageEndsAtMs: (row['stage_ends_at'] as num?)?.toInt(),
      stagePausedAtMs: (row['stage_paused_at'] as num?)?.toInt(),
      startedAtMs: (row['started_at']! as num).toInt(),
      finishedBakingAtMs: (row['finished_baking_at'] as num?)?.toInt(),
      completedAtMs: (row['completed_at'] as num?)?.toInt(),
      ingredientsCostCup: (row['ingredients_cost_cup']! as num).toInt(),
      extrasCostCup: (row['extras_cost_cup']! as num).toInt(),
      totalCostCup: (row['total_cost_cup']! as num).toInt(),
      stages: stages,
      qualityCheck: qc,
      soldUnits: directSold + settledSold,
      directSoldUnits: directSold,
      deliveredNetUnits: deliveredTotal - settledReturned,
      homeLostUnits: homeLost,
      totalLostUnits: allLost + settledLost,
      revenueCup: directRevenue + settledRevenue,
    );
  }

  @override
  Future<BatchDto> insertBakingBatch(NewBatchDraft draft) async {
    final now = DateTime.now();
    final nowMs = now.millisecondsSinceEpoch;
    final batchId = 'batch_${draft.productId}_${draft.batchNumber}_$nowMs';

    // Nunca 0 min: si no, AppViewModel/OvenTimer completan la tanda al instante
    // y S24 abre en «¡Listo!» en vez del temporizador.
    final firstMinutes =
        (draft.stages.isNotEmpty ? draft.stages.first.minutes : 10).clamp(
          1,
          240,
        );
    final stageEndsMs = now
        .add(Duration(minutes: firstMinutes))
        .millisecondsSinceEpoch;

    await _database.transaction((txn) async {
      await txn.insert('batches', {
        'id': batchId,
        'product_id': draft.productId,
        'version_id': draft.versionId,
        'batch_number': draft.batchNumber,
        'multiplier': draft.multiplier,
        'expected_units': draft.expectedUnits,
        'status': 'baking',
        'current_stage_index': 0,
        'stage_started_at': nowMs,
        'stage_ends_at': stageEndsMs,
        'started_at': nowMs,
        'finished_baking_at': null,
        'completed_at': null,
        'ingredients_cost_cup': draft.ingredientsCostCup,
        'extras_cost_cup': draft.extrasCostCup,
        'total_cost_cup': draft.totalCostCup,
      });

      await _writeBatchIngredientsExtrasStagesAndStock(
        txn,
        draft: draft,
        batchId: batchId,
        nowMs: nowMs,
        defaultStageMinutes: firstMinutes,
      );
    });

    final created = await fetchBatchById(batchId);
    return created!;
  }

  @override
  Future<BatchDto> insertCompletedBatch(
    NewBatchDraft draft, {
    required int goodUnits,
    int defectiveUnits = 0,
  }) async {
    final safeGood = goodUnits < 0 ? 0 : goodUnits;
    final safeDefective = defectiveUnits < 0 ? 0 : defectiveUnits;
    if (safeGood <= 0) {
      throw ArgumentError('goodUnits debe ser mayor que 0');
    }

    final now = DateTime.now();
    final nowMs = now.millisecondsSinceEpoch;
    final batchId = 'batch_${draft.productId}_${draft.batchNumber}_$nowMs';
    final lastStageIndex = draft.stages.isEmpty
        ? 0
        : (draft.stages.length - 1).clamp(0, 99);
    final defaultStageMinutes =
        (draft.stages.isNotEmpty ? draft.stages.first.minutes : 10).clamp(
          1,
          240,
        );

    await _database.transaction((txn) async {
      await txn.insert('batches', {
        'id': batchId,
        'product_id': draft.productId,
        'version_id': draft.versionId,
        'batch_number': draft.batchNumber,
        'multiplier': draft.multiplier,
        'expected_units': draft.expectedUnits,
        'status': 'completed',
        'current_stage_index': lastStageIndex,
        'stage_started_at': nowMs,
        'stage_ends_at': nowMs,
        'started_at': nowMs,
        'finished_baking_at': nowMs,
        'completed_at': nowMs,
        'ingredients_cost_cup': draft.ingredientsCostCup,
        'extras_cost_cup': draft.extrasCostCup,
        'total_cost_cup': draft.totalCostCup,
      });

      await _writeBatchIngredientsExtrasStagesAndStock(
        txn,
        draft: draft,
        batchId: batchId,
        nowMs: nowMs,
        defaultStageMinutes: defaultStageMinutes,
      );

      // QC mínimo: unidades buenas/defectuosas; sin foto ni nota (MVP «Ya lo hice»).
      await txn.insert('quality_checks', {
        'batch_id': batchId,
        'good_units': safeGood,
        'defective_units': safeDefective,
        'rating': 3,
        'liked_tags': '',
        'missed_tags': '',
        'next_change_note': null,
        'voice_note_duration_sec': null,
        'voice_note_path': null,
        'voice_bars_json': null,
        'has_photo': 0,
        'photo_path': null,
        'created_at': nowMs,
      });
    });

    final created = await fetchBatchById(batchId);
    return created!;
  }

  /// Ingredientes congelados, gastos extra, etapas y descuento de almacén.
  Future<void> _writeBatchIngredientsExtrasStagesAndStock(
    Transaction txn, {
    required NewBatchDraft draft,
    required String batchId,
    required int nowMs,
    required int defaultStageMinutes,
  }) async {
    for (var i = 0; i < draft.ingredients.length; i++) {
      final ing = draft.ingredients[i];
      await txn.insert('batch_ingredients', {
        'id': 'bi_${batchId}_$i',
        'batch_id': batchId,
        'supply_id': ing.supplyId,
        'supply_name': ing.supplyName,
        'quantity': ing.scaledQuantity(draft.multiplier),
        'unit': ing.unit,
        'frozen_unit_price_cup': ing.unitPriceCup,
        'line_cost_cup': ing.costForMultiplier(draft.multiplier),
      });
    }

    // Descontar del almacén cada insumo consumido por la tanda.
    if (draft.ingredients.isNotEmpty) {
      final prodNameRows = await txn.query(
        'products',
        columns: ['name'],
        where: 'id = ?',
        whereArgs: [draft.productId],
        limit: 1,
      );
      final prodName = prodNameRows.isNotEmpty
          ? prodNameRows.first['name']! as String
          : '';
      final moveNote = prodName.isNotEmpty
          ? '$prodName · T${draft.batchNumber}'
          : 'Tanda ${draft.batchNumber}';

      final supIds = draft.ingredients
          .map((e) => e.supplyId)
          .whereType<String>()
          .toSet()
          .toList();
      if (supIds.isNotEmpty) {
        final ph = List.filled(supIds.length, '?').join(',');
        final supRows = await txn.rawQuery(
          'SELECT id, buy_unit, stock_quantity FROM supplies WHERE id IN ($ph)',
          supIds,
        );
        final stockMap = <String, ({String buyUnit, double stock})>{};
        for (final s in supRows) {
          stockMap[s['id']! as String] = (
            buyUnit: s['buy_unit']! as String,
            stock: (s['stock_quantity'] as num?)?.toDouble() ?? 0.0,
          );
        }
        final convRows = await txn.rawQuery(
          'SELECT supply_id, recipe_unit, units_per_buy_unit FROM supply_conversions WHERE supply_id IN ($ph)',
          supIds,
        );
        final convMap = <String, Map<String, double>>{};
        for (final c in convRows) {
          final sid = c['supply_id']! as String;
          convMap.putIfAbsent(sid, () => {})[c['recipe_unit']! as String] =
              (c['units_per_buy_unit']! as num).toDouble();
        }

        for (var i = 0; i < draft.ingredients.length; i++) {
          final ing = draft.ingredients[i];
          final supId = ing.supplyId;
          final sup = supId != null ? stockMap[supId] : null;
          if (supId == null || sup == null) continue;
          final usedQty = ing.scaledQuantity(draft.multiplier);
          if (usedQty <= 0) continue;
          final deductBuyUnit = SupplyCostMath.quantityInBuyUnit(
            quantity: usedQty,
            recipeUnit: ing.unit,
            buyUnit: sup.buyUnit,
            customConversions: convMap[supId],
          );
          if (deductBuyUnit <= 0) continue;
          final rawNext = sup.stock - deductBuyUnit;
          final nextStock = rawNext < 0 ? 0.0 : rawNext;
          stockMap[supId] = (buyUnit: sup.buyUnit, stock: nextStock);
          // Solo lo que de verdad salió del almacén (el stock no baja de 0).
          final taken = sup.stock - nextStock;
          if (taken <= 0) continue;

          await txn.update(
            'supplies',
            {'stock_quantity': nextStock},
            where: 'id = ?',
            whereArgs: [supId],
          );
          await txn.insert('supply_movements', {
            'id': 'sm_bu_${batchId}_$i',
            'supply_id': supId,
            'kind': 'batch_use',
            'delta_qty': -taken,
            'resulting_stock': nextStock,
            'cost_impact_cup': 0,
            'batch_id': batchId,
            'note': moveNote,
            'created_at': nowMs + i,
          });
        }
      }
    }

    for (var i = 0; i < draft.extraCosts.length; i++) {
      final ext = draft.extraCosts[i];
      await txn.insert('batch_extra_costs', {
        'id': 'be_${batchId}_$i',
        'batch_id': batchId,
        'label': ext.label,
        'amount_cup': ext.amountCup,
      });
    }

    if (draft.stages.isEmpty) {
      await txn.insert('batch_stages', {
        'id': 'bs_${batchId}_0',
        'batch_id': batchId,
        'stage_index': 0,
        'name': 'Hornear',
        'temperature_note': '',
        'minutes': defaultStageMinutes,
      });
    } else {
      for (var i = 0; i < draft.stages.length; i++) {
        final st = draft.stages[i];
        await txn.insert('batch_stages', {
          'id': 'bs_${batchId}_$i',
          'batch_id': batchId,
          'stage_index': i,
          'name': st.name,
          'temperature_note': st.temperatureNote,
          'minutes': st.minutes.clamp(1, 240),
        });
      }
    }
  }

  @override
  Future<BatchDto?> addMinutesToCurrentStage(
    String batchId,
    int extraMinutes,
  ) async {
    final current = await fetchBatchById(batchId);
    if (current == null) return null;

    final now = DateTime.now();
    // En pausa el reloj se detuvo en stage_paused_at, no en «ahora».
    final refMs = current.stagePausedAtMs ?? now.millisecondsSinceEpoch;
    final baseEnd = DateTime.fromMillisecondsSinceEpoch(
      current.stageEndsAtMs != null && current.stageEndsAtMs! > refMs
          ? current.stageEndsAtMs!
          : refMs,
    );
    final newEnd = baseEnd.add(Duration(minutes: extraMinutes));

    await _database.transaction((txn) async {
      final gasDeltaCup = extraMinutes * 10;
      await txn.rawUpdate(
        '''
        UPDATE batches
        SET status = 'baking',
            stage_ends_at = ?,
            finished_baking_at = NULL,
            extras_cost_cup = extras_cost_cup + ?,
            total_cost_cup = total_cost_cup + ?
        WHERE id = ?
        ''',
        [newEnd.millisecondsSinceEpoch, gasDeltaCup, gasDeltaCup, batchId],
      );
      await txn.rawUpdate(
        '''
        UPDATE batch_stages
        SET minutes = minutes + ?
        WHERE batch_id = ? AND stage_index = ?
        ''',
        [extraMinutes, batchId, current.currentStageIndex],
      );

      // Mantener sincronizado el evento automático de gas extra en S29.
      final existingOven = await txn.query(
        'batch_events',
        where: 'batch_id = ? AND kind = ?',
        whereArgs: [batchId, 'extra_oven_min'],
        limit: 1,
      );
      if (existingOven.isNotEmpty) {
        final prevMin = (existingOven.first['delta_value']! as num).toDouble();
        final prevCost = (existingOven.first['cost_delta_cup']! as num).toInt();
        await txn.update(
          'batch_events',
          {
            'delta_value': prevMin + extraMinutes,
            'cost_delta_cup': prevCost + gasDeltaCup,
            'created_at': now.millisecondsSinceEpoch,
          },
          where: 'id = ?',
          whereArgs: [existingOven.first['id']],
        );
      } else {
        await txn.insert('batch_events', {
          'id': 'bev_${batchId}_oven_${now.millisecondsSinceEpoch}',
          'batch_id': batchId,
          'kind': 'extra_oven_min',
          'supply_id': null,
          'supply_name': null,
          'unit': 'min',
          'delta_value': extraMinutes.toDouble(),
          'base_value': null,
          'cost_delta_cup': gasDeltaCup,
          'units_delta': 0,
          'created_at': now.millisecondsSinceEpoch,
        });
      }
    });

    return fetchBatchById(batchId);
  }

  @override
  Future<bool> cancelBakingBatch(String batchId) async {
    final current = await fetchBatchById(batchId);
    if (current == null || current.statusRaw != 'baking') return false;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final note = '${current.productName} · T${current.batchNumber} · cancelada';

    await _database.transaction((txn) async {
      // Neto que la tanda sacó de cada insumo (uso inicial + ajustes de S29).
      final netRows = await txn.rawQuery(
        '''
        SELECT supply_id, SUM(delta_qty) AS net
        FROM supply_movements
        WHERE batch_id = ?
        GROUP BY supply_id
        ''',
        [batchId],
      );
      var i = 0;
      for (final row in netRows) {
        final supId = row['supply_id']! as String;
        final giveBack = -((row['net'] as num?)?.toDouble() ?? 0);
        if (giveBack <= 0) continue;
        final supRows = await txn.query(
          'supplies',
          columns: ['stock_quantity'],
          where: 'id = ?',
          whereArgs: [supId],
          limit: 1,
        );
        if (supRows.isEmpty) continue;
        final stock =
            (supRows.first['stock_quantity'] as num?)?.toDouble() ?? 0;
        final nextStock = stock + giveBack;
        await txn.update(
          'supplies',
          {'stock_quantity': nextStock},
          where: 'id = ?',
          whereArgs: [supId],
        );
        await txn.insert('supply_movements', {
          'id': 'sm_bc_${batchId}_$i',
          'supply_id': supId,
          'kind': 'batch_adjust',
          'delta_qty': giveBack,
          'resulting_stock': nextStock,
          'cost_impact_cup': 0,
          'batch_id': batchId,
          'note': note,
          'created_at': nowMs + i,
        });
        i++;
      }
      // Etapas, ingredientes, extras y eventos caen en cascada.
      await txn.delete('batches', where: 'id = ?', whereArgs: [batchId]);
    });
    return true;
  }

  @override
  Future<DeleteBatchResult> deleteBatchIfUnused(String batchId) async {
    final current = await fetchBatchById(batchId);
    if (current == null) return DeleteBatchResult.notFound;

    final db = _database.db;
    final salesCount =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) AS cnt FROM sales WHERE batch_id = ?',
            [batchId],
          ),
        ) ??
        0;
    final deliveriesCount =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) AS cnt FROM deliveries WHERE batch_id = ?',
            [batchId],
          ),
        ) ??
        0;
    final lossesCount =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) AS cnt FROM losses WHERE batch_id = ?',
            [batchId],
          ),
        ) ??
        0;
    if (salesCount + deliveriesCount + lossesCount > 0) {
      return DeleteBatchResult.hasMovements;
    }

    // En horno: reponer almacén y borrar (misma lógica que cancelar).
    if (current.statusRaw == 'baking') {
      final cancelled = await cancelBakingBatch(batchId);
      return cancelled
          ? DeleteBatchResult.deleted
          : DeleteBatchResult.notFound;
    }

    // Completada / QC sin movimientos: borrar sin reponer insumos.
    await db.delete('batches', where: 'id = ?', whereArgs: [batchId]);
    return DeleteBatchResult.deleted;
  }

  @override
  Future<BatchDto?> pauseCurrentStage(String batchId) async {
    final current = await fetchBatchById(batchId);
    if (current == null ||
        current.statusRaw != 'baking' ||
        current.stagePausedAtMs != null) {
      return current;
    }
    await _database.db.update(
      'batches',
      {'stage_paused_at': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [batchId],
    );
    return fetchBatchById(batchId);
  }

  @override
  Future<BatchDto?> resumeCurrentStage(String batchId) async {
    final current = await fetchBatchById(batchId);
    final pausedMs = current?.stagePausedAtMs;
    if (current == null || pausedMs == null) return current;
    // Corre inicio y fin de la etapa lo que duró la pausa.
    final pausedFor = DateTime.now().millisecondsSinceEpoch - pausedMs;
    await _database.db.rawUpdate(
      '''
      UPDATE batches
      SET stage_started_at = stage_started_at + ?,
          stage_ends_at = stage_ends_at + ?,
          stage_paused_at = NULL
      WHERE id = ?
      ''',
      [pausedFor, pausedFor, batchId],
    );
    return fetchBatchById(batchId);
  }

  @override
  Future<({BatchDto? batch, bool changed})> healStageEndsAtIfNeeded(
    String batchId,
  ) async {
    final current = await fetchBatchById(batchId);
    if (current == null ||
        current.statusRaw != 'baking' ||
        current.stagePausedAtMs != null) {
      return (batch: current, changed: false);
    }

    final now = DateTime.now();
    final nowMs = now.millisecondsSinceEpoch;
    final endsMs = current.stageEndsAtMs;
    // Ya tiene margen suficiente: no tocar.
    if (endsMs != null && endsMs > nowMs + 2000) {
      return (batch: current, changed: false);
    }

    final startedMs = current.stageStartedAtMs ?? nowMs;
    final startedAt = DateTime.fromMillisecondsSinceEpoch(startedMs);
    final age = now.difference(startedAt);
    // Solo reparamos tandas recién metidas (no etapas que sí vencieron).
    if (age > const Duration(seconds: 8)) {
      return (batch: current, changed: false);
    }

    final stage = current.stages.isEmpty
        ? null
        : current.stages[current.currentStageIndex.clamp(
            0,
            current.stages.length - 1,
          )];
    final mins = (stage?.minutes ?? 10).clamp(1, 240);
    final repairedEnd = startedAt.add(Duration(minutes: mins));
    final repairedMs = repairedEnd.isAfter(now)
        ? repairedEnd.millisecondsSinceEpoch
        : now.add(Duration(minutes: mins)).millisecondsSinceEpoch;

    await _database.db.update(
      'batches',
      {'stage_ends_at': repairedMs},
      where: 'id = ?',
      whereArgs: [batchId],
    );
    final updated = await fetchBatchById(batchId);
    return (batch: updated, changed: true);
  }

  @override
  Future<BatchDto?> completeCurrentStage(
    String batchId, {
    bool force = false,
  }) async {
    final current = await fetchBatchById(batchId);
    if (current == null) return null;
    if (current.statusRaw != 'baking') return current;
    // Sin etapas cargadas no cerramos el horno (evitar pending_qc fantasma).
    if (current.stages.isEmpty) {
      return current;
    }

    final now = DateTime.now();
    final nowMs = now.millisecondsSinceEpoch;

    // Auto-avance: no cerrar si el fin sigue en el futuro (o recién empezó).
    if (!force) {
      if (current.stagePausedAtMs != null) return current;
      final endsMs = current.stageEndsAtMs;
      if (endsMs != null && endsMs > nowMs + 1500) {
        return current;
      }
      final startedMs = current.stageStartedAtMs;
      if (startedMs != null &&
          nowMs - startedMs < const Duration(seconds: 5).inMilliseconds) {
        final healed = await healStageEndsAtIfNeeded(batchId);
        return healed.batch ?? current;
      }
    }

    final nextIndex = current.currentStageIndex + 1;

    if (nextIndex < current.stages.length) {
      final nextStage = current.stages[nextIndex];
      final nextMins = nextStage.minutes.clamp(1, 240);
      final nextEndMs = now
          .add(Duration(minutes: nextMins))
          .millisecondsSinceEpoch;
      await _database.db.update(
        'batches',
        {
          'current_stage_index': nextIndex,
          'stage_started_at': nowMs,
          'stage_ends_at': nextEndMs,
          'stage_paused_at': null,
        },
        where: 'id = ?',
        whereArgs: [batchId],
      );
    } else {
      await _database.db.update(
        'batches',
        {
          'status': 'pending_qc',
          'stage_ends_at': nowMs,
          'stage_paused_at': null,
          'finished_baking_at': nowMs,
        },
        where: 'id = ?',
        whereArgs: [batchId],
      );
    }

    return fetchBatchById(batchId);
  }

  @override
  Future<BatchDto?> upsertQualityCheck(QualityCheckDto dto) async {
    await _database.transaction((txn) async {
      await txn.rawInsert(
        '''
        INSERT OR REPLACE INTO quality_checks (
          batch_id, good_units, defective_units, rating, liked_tags,
          missed_tags, next_change_note, voice_note_duration_sec,
          voice_note_path, voice_bars_json, has_photo, photo_path, created_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ''',
        [
          dto.batchId,
          dto.goodUnits,
          dto.defectiveUnits,
          dto.rating,
          dto.likedTagsRaw,
          dto.missedTagsRaw,
          dto.nextChangeNote,
          dto.voiceNoteDurationSec,
          dto.voiceNotePath,
          dto.voiceBarsJson,
          dto.hasPhoto ? 1 : 0,
          dto.photoPath,
          dto.createdAtMs,
        ],
      );

      await txn.update(
        'batches',
        {'status': 'completed', 'completed_at': dto.createdAtMs},
        where: 'id = ?',
        whereArgs: [dto.batchId],
      );
    });

    return fetchBatchById(dto.batchId);
  }

  @override
  Future<BatchDetailDto?> fetchBatchDetail(String batchId) async {
    final batch = await fetchBatchById(batchId);
    if (batch == null) return null;

    final db = _database.db;
    final prodRows = await db.query(
      'products',
      columns: ['default_price_cup'],
      where: 'id = ?',
      whereArgs: [batch.productId],
      limit: 1,
    );
    final defaultPriceCup = prodRows.isNotEmpty
        ? (prodRows.first['default_price_cup']! as num).toInt()
        : 0;

    final ingRows = await db.rawQuery(
      '''
      SELECT
        bi.*,
        s.buy_unit AS supply_buy_unit
      FROM batch_ingredients bi
      LEFT JOIN supplies s ON s.id = bi.supply_id
      WHERE bi.batch_id = ?
      ORDER BY bi.id ASC
      ''',
      [batchId],
    );

    final convBySupply = <String, Map<String, double>>{};
    final ingSupplyIds = ingRows
        .map((r) => r['supply_id'] as String?)
        .whereType<String>()
        .toSet()
        .toList();
    if (ingSupplyIds.isNotEmpty) {
      final ph = List.filled(ingSupplyIds.length, '?').join(',');
      final convRows = await db.rawQuery(
        'SELECT supply_id, recipe_unit, units_per_buy_unit FROM supply_conversions WHERE supply_id IN ($ph)',
        ingSupplyIds,
      );
      for (final c in convRows) {
        final sid = c['supply_id']! as String;
        convBySupply.putIfAbsent(sid, () => {})[c['recipe_unit']! as String] =
            (c['units_per_buy_unit']! as num).toDouble();
      }
    }

    var ingredients = ingRows.map((r) {
      final sid = r['supply_id'] as String?;
      final buyUnit =
          (r['supply_buy_unit'] as String?) ?? (r['unit']! as String);
      final factor = SupplyCostMath.toBuyUnitFactor(
        recipeUnit: r['unit']! as String,
        buyUnit: buyUnit,
        customConversions: sid != null ? convBySupply[sid] : null,
      );
      return BatchIngredientLineDto.fromMap(
        r,
        buyUnit: r['supply_buy_unit'] as String?,
        conversionFactorToBuyUnit: factor,
      );
    }).toList();

    // Si es una tanda histórica sin snapshot explícito en batch_ingredients,
    // usamos los ingredientes actuales de su versión como referencia para S29.
    if (ingredients.isEmpty) {
      final fallbackRows = await db.rawQuery(
        '''
        SELECT
          ri.id,
          ri.supply_id,
          s.name AS supply_name,
          s.buy_unit,
          ri.quantity,
          ri.unit,
          s.last_price_cup
        FROM recipe_ingredients ri
        INNER JOIN supplies s ON s.id = ri.supply_id
        WHERE ri.version_id = ?
        ORDER BY ri.sort_order ASC, s.name ASC
        ''',
        [batch.versionId],
      );
      final fbIds = fallbackRows
          .map((r) => r['supply_id'] as String?)
          .whereType<String>()
          .toSet()
          .toList();
      final fbConv = <String, Map<String, double>>{};
      if (fbIds.isNotEmpty) {
        final ph = List.filled(fbIds.length, '?').join(',');
        final convRows = await db.rawQuery(
          'SELECT supply_id, recipe_unit, units_per_buy_unit FROM supply_conversions WHERE supply_id IN ($ph)',
          fbIds,
        );
        for (final c in convRows) {
          final sid = c['supply_id']! as String;
          fbConv.putIfAbsent(sid, () => {})[c['recipe_unit']! as String] =
              (c['units_per_buy_unit']! as num).toDouble();
        }
      }
      ingredients = fallbackRows.map((r) {
        final sid = r['supply_id'] as String?;
        final qty = (r['quantity']! as num).toDouble() * batch.multiplier;
        final unit = r['unit']! as String;
        final buyUnit = r['buy_unit']! as String;
        final unitPrice = (r['last_price_cup']! as num).toInt();
        final conv = sid != null ? fbConv[sid] : null;
        final factor = SupplyCostMath.toBuyUnitFactor(
          recipeUnit: unit,
          buyUnit: buyUnit,
          customConversions: conv,
        );
        final lineCost = SupplyCostMath.lineCostCup(
          quantity: qty,
          recipeUnit: unit,
          buyUnit: buyUnit,
          buyUnitPriceCup: unitPrice,
          customConversions: conv,
        );
        return BatchIngredientLineDto(
          id: 'ref_${r['id']! as String}',
          supplyId: sid,
          supplyName: r['supply_name']! as String,
          quantity: qty,
          unit: unit,
          buyUnit: buyUnit,
          conversionFactorToBuyUnit: factor,
          frozenUnitPriceCup: unitPrice,
          lineCostCup: lineCost,
        );
      }).toList();
    }

    final extraRows = await db.query(
      'batch_extra_costs',
      where: 'batch_id = ?',
      whereArgs: [batchId],
      orderBy: 'id ASC',
    );
    final extraCosts = extraRows.map(BatchExtraCostDto.fromMap).toList();

    final eventRows = await db.query(
      'batch_events',
      where: 'batch_id = ?',
      whereArgs: [batchId],
      orderBy: 'created_at ASC',
    );
    final events = eventRows.map(BatchEventDto.fromMap).toList();

    final eventCostDelta = events.fold<int>(0, (s, e) => s + e.costDeltaCup);
    final eventUnitsDelta = events.fold<int>(0, (s, e) => s + e.unitsDelta);
    final baseTotalCost = (batch.totalCostCup - eventCostDelta).clamp(
      0,
      1 << 30,
    );
    final baseExpectedUnits = (batch.expectedUnits - eventUnitsDelta).clamp(
      1,
      1 << 20,
    );

    // Unidades actualmente en lugares provenientes de esta tanda.
    final delivOpenRow = await db.rawQuery(
      '''
      SELECT
        COALESCE(SUM(d.units_delivered), 0) AS delivered,
        COALESCE((
          SELECT SUM(s.units_sold + s.units_lost + s.units_returned)
          FROM settlements s
          INNER JOIN deliveries d2 ON d2.id = s.delivery_id
          WHERE d2.batch_id = ?
        ), 0) AS accounted
      FROM deliveries d
      WHERE d.batch_id = ?
      ''',
      [batchId, batchId],
    );
    final rawInPlaces =
        (delivOpenRow.first['delivered']! as num).toInt() -
        (delivOpenRow.first['accounted']! as num).toInt();
    final unitsInPlaces = rawInPlaces < 0 ? 0 : rawInPlaces;

    final goodUnits = batch.qualityCheck?.goodUnits ?? batch.expectedUnits;

    final movements = <BatchMovementDto>[];

    // 1) Ventas directas en casa (agrupadas por grupo de venta para S33)
    final saleRows = await db.rawQuery(
      '''
      SELECT
        COALESCE(sale_group_id, id) AS grp_id,
        COALESCE(SUM(units_sold), 0) AS units,
        COALESCE(SUM(total_amount_cup), 0) AS amount,
        MAX(payment_method) AS payment_method,
        MAX(sold_at) AS sold_at
      FROM sales
      WHERE batch_id = ?
      GROUP BY COALESCE(sale_group_id, id)
      ORDER BY sold_at DESC
      ''',
      [batchId],
    );
    for (final r in saleRows) {
      final grpId = r['grp_id']! as String;
      final units = (r['units']! as num).toInt();
      final amount = (r['amount']! as num).toInt();
      final payRaw = r['payment_method']! as String;
      final payLabel = payRaw == 'transfer' ? 'transferencia' : 'efectivo';
      movements.add(
        BatchMovementDto(
          id: 'mv_sale_$grpId',
          saleGroupId: grpId,
          kind: BatchMovementKind.homeSale,
          title: '$units vendidas en casa',
          subtitle: payLabel,
          amountCup: amount,
          units: units,
          timestampMs: (r['sold_at']! as num).toInt(),
        ),
      );
    }

    // 2) Cuadres con ventas en lugares
    final settleRows = await db.rawQuery(
      '''
      SELECT
        s.id,
        s.units_sold,
        s.expected_amount_cup,
        s.settled_at,
        sp.name AS point_name
      FROM settlements s
      INNER JOIN deliveries d ON d.id = s.delivery_id
      INNER JOIN selling_points sp ON sp.id = s.selling_point_id
      WHERE d.batch_id = ? AND s.units_sold > 0
      ORDER BY s.settled_at DESC
      ''',
      [batchId],
    );
    for (final r in settleRows) {
      final units = (r['units_sold']! as num).toInt();
      final amount = (r['expected_amount_cup']! as num).toInt();
      final pointName = r['point_name']! as String;
      movements.add(
        BatchMovementDto(
          id: 'mv_set_${r['id']! as String}',
          kind: BatchMovementKind.settlement,
          title: 'Cuadre · $units vendidas',
          subtitle: pointName,
          amountCup: amount,
          units: units,
          timestampMs: (r['settled_at']! as num).toInt(),
        ),
      );
    }

    // 3) Entregas a lugares
    final delivRows = await db.rawQuery(
      '''
      SELECT
        d.id,
        d.units_delivered,
        d.delivered_at,
        sp.name AS point_name
      FROM deliveries d
      INNER JOIN selling_points sp ON sp.id = d.selling_point_id
      WHERE d.batch_id = ?
      ORDER BY d.delivered_at DESC
      ''',
      [batchId],
    );
    for (final r in delivRows) {
      final units = (r['units_delivered']! as num).toInt();
      final pointName = r['point_name']! as String;
      movements.add(
        BatchMovementDto(
          id: 'mv_del_${r['id']! as String}',
          kind: BatchMovementKind.delivery,
          title: 'Llevaste $units',
          subtitle: pointName,
          amountCup: null,
          units: units,
          timestampMs: (r['delivered_at']! as num).toInt(),
        ),
      );
    }

    // 4) Pérdidas asociadas a la tanda (en casa o en lugares)
    final lossRows = await db.rawQuery(
      '''
      SELECT
        l.id,
        l.units_lost,
        l.reason,
        l.recorded_at,
        sp.name AS point_name
      FROM losses l
      LEFT JOIN selling_points sp ON sp.id = l.selling_point_id
      WHERE l.batch_id = ?
      ORDER BY l.recorded_at DESC
      ''',
      [batchId],
    );
    for (final r in lossRows) {
      final units = (r['units_lost']! as num).toInt();
      final reason = r['reason']! as String;
      final pointName = r['point_name'] as String?;
      final lossCost = BatchCostMath.proportionalCostCup(
        units: units,
        totalCostCup: batch.totalCostCup,
        goodUnits: goodUnits,
      );
      movements.add(
        BatchMovementDto(
          id: 'mv_loss_${r['id']! as String}',
          kind: BatchMovementKind.loss,
          title: '$units perdidas',
          subtitle: pointName != null ? '$pointName · $reason' : reason,
          amountCup: -lossCost,
          units: units,
          timestampMs: (r['recorded_at']! as num).toInt(),
        ),
      );
    }

    movements.sort((a, b) => b.timestampMs.compareTo(a.timestampMs));

    return BatchDetailDto(
      batch: batch,
      productDefaultPriceCup: defaultPriceCup,
      baseRecipeTotalCostCup: baseTotalCost,
      baseExpectedUnits: baseExpectedUnits,
      unitsInPlaces: unitsInPlaces,
      ingredients: ingredients,
      extraCosts: extraCosts,
      events: events,
      movements: movements,
    );
  }

  @override
  Future<BatchDetailDto?> replaceBatchEvents({
    required String batchId,
    required List<BatchEventDraftDto> events,
  }) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final found = await _database.transaction((txn) async {
      final rows = await txn.query(
        'batches',
        where: 'id = ?',
        whereArgs: [batchId],
        limit: 1,
      );
      if (rows.isEmpty) return false;
      final row = rows.first;
      final curIngCost = (row['ingredients_cost_cup']! as num).toInt();
      final curExtCost = (row['extras_cost_cup']! as num).toInt();
      final curExpected = (row['expected_units']! as num).toInt();

      final prevEvents = await txn.query(
        'batch_events',
        where: 'batch_id = ?',
        whereArgs: [batchId],
      );
      var prevIngDelta = 0;
      var prevExtDelta = 0;
      var prevUnitsDelta = 0;
      var prevBurnedUnits = 0;
      for (final pe in prevEvents) {
        final kind = pe['kind']! as String;
        final cDelta = (pe['cost_delta_cup']! as num).toInt();
        final uDelta = (pe['units_delta']! as num).toInt();
        if (kind == 'extra_oven_min') {
          prevExtDelta += cDelta;
        } else {
          prevIngDelta += cDelta;
        }
        prevUnitsDelta += uDelta;
        if (kind == 'burned_lost') {
          prevBurnedUnits += (-uDelta);
        }
      }

      var newIngDelta = 0;
      var newExtDelta = 0;
      var newUnitsDelta = 0;
      var newBurnedUnits = 0;
      for (final ev in events) {
        if (ev.kindRaw == 'extra_oven_min') {
          newExtDelta += ev.costDeltaCup;
        } else {
          newIngDelta += ev.costDeltaCup;
        }
        newUnitsDelta += ev.unitsDelta;
        if (ev.kindRaw == 'burned_lost') {
          newBurnedUnits += (-ev.unitsDelta);
        }
      }

      final nextIngCost = (curIngCost - prevIngDelta + newIngDelta).clamp(
        0,
        1 << 30,
      );
      final nextExtCost = (curExtCost - prevExtDelta + newExtDelta).clamp(
        0,
        1 << 30,
      );
      final nextExpected = (curExpected - prevUnitsDelta + newUnitsDelta).clamp(
        1,
        1 << 20,
      );

      await txn.delete(
        'batch_events',
        where: 'batch_id = ?',
        whereArgs: [batchId],
      );

      for (var i = 0; i < events.length; i++) {
        final ev = events[i];
        await txn.insert('batch_events', {
          'id': 'bev_${batchId}_${nowMs}_$i',
          'batch_id': batchId,
          'kind': ev.kindRaw,
          'supply_id': ev.supplyId,
          'supply_name': ev.supplyName,
          'unit': ev.unit,
          'delta_value': ev.deltaValue,
          'base_value': ev.baseValue,
          'cost_delta_cup': ev.costDeltaCup,
          'units_delta': ev.unitsDelta,
          'created_at': nowMs + i,
        });
      }

      await txn.update(
        'batches',
        {
          'ingredients_cost_cup': nextIngCost,
          'extras_cost_cup': nextExtCost,
          'total_cost_cup': nextIngCost + nextExtCost,
          'expected_units': nextExpected,
        },
        where: 'id = ?',
        whereArgs: [batchId],
      );

      // Sincronizar ajuste en almacén si cambian eventos de variación de ingrediente.
      final adjSupplyIds = <String>{
        for (final pe in prevEvents)
          if (pe['kind'] == 'ingredient_delta' && pe['supply_id'] != null)
            pe['supply_id']! as String,
        for (final ev in events)
          if (ev.kindRaw == 'ingredient_delta' && ev.supplyId != null)
            ev.supplyId!,
      }.toList();

      if (adjSupplyIds.isNotEmpty) {
        final batchNum = (row['batch_number']! as num).toInt();
        final ph = List.filled(adjSupplyIds.length, '?').join(',');
        final supRows = await txn.rawQuery(
          'SELECT id, buy_unit, stock_quantity FROM supplies WHERE id IN ($ph)',
          adjSupplyIds,
        );
        final supMap = <String, ({String buyUnit, double stock})>{};
        for (final s in supRows) {
          supMap[s['id']! as String] = (
            buyUnit: s['buy_unit']! as String,
            stock: (s['stock_quantity'] as num?)?.toDouble() ?? 0.0,
          );
        }
        final convRows = await txn.rawQuery(
          'SELECT supply_id, recipe_unit, units_per_buy_unit FROM supply_conversions WHERE supply_id IN ($ph)',
          adjSupplyIds,
        );
        final convMap = <String, Map<String, double>>{};
        for (final c in convRows) {
          final sid = c['supply_id']! as String;
          convMap.putIfAbsent(sid, () => {})[c['recipe_unit']! as String] =
              (c['units_per_buy_unit']! as num).toDouble();
        }

        final prevDeltaBySup = <String, double>{};
        for (final pe in prevEvents) {
          if (pe['kind'] != 'ingredient_delta') continue;
          final sid = pe['supply_id'] as String?;
          final unit = pe['unit'] as String?;
          final sup = sid != null ? supMap[sid] : null;
          if (sid == null || unit == null || sup == null) continue;
          final d = (pe['delta_value']! as num).toDouble();
          final inBuy = SupplyCostMath.quantityInBuyUnit(
            quantity: d.abs(),
            recipeUnit: unit,
            buyUnit: sup.buyUnit,
            customConversions: convMap[sid],
          );
          final signed = d < 0 ? -inBuy : inBuy;
          prevDeltaBySup[sid] = (prevDeltaBySup[sid] ?? 0) + signed;
        }

        final newDeltaBySup = <String, double>{};
        for (final ev in events) {
          if (ev.kindRaw != 'ingredient_delta') continue;
          final sid = ev.supplyId;
          final unit = ev.unit;
          final sup = sid != null ? supMap[sid] : null;
          if (sid == null || unit == null || sup == null) continue;
          final inBuy = SupplyCostMath.quantityInBuyUnit(
            quantity: ev.deltaValue.abs(),
            recipeUnit: unit,
            buyUnit: sup.buyUnit,
            customConversions: convMap[sid],
          );
          final signed = ev.deltaValue < 0 ? -inBuy : inBuy;
          newDeltaBySup[sid] = (newDeltaBySup[sid] ?? 0) + signed;
        }

        var seq = 0;
        for (final sid in adjSupplyIds) {
          final sup = supMap[sid];
          if (sup == null) continue;
          // Si antes consumió +prev y ahora +new, al almacén le entra (prev - new).
          final stockDiff =
              (prevDeltaBySup[sid] ?? 0.0) - (newDeltaBySup[sid] ?? 0.0);
          if (stockDiff.abs() < 0.0001) continue;
          final nextStock = (sup.stock + stockDiff).clamp(0.0, double.infinity);
          final applied = nextStock - sup.stock;
          if (applied.abs() < 0.0001) continue;
          await txn.update(
            'supplies',
            {'stock_quantity': nextStock},
            where: 'id = ?',
            whereArgs: [sid],
          );
          await txn.insert('supply_movements', {
            'id': 'sm_ba_${batchId}_${nowMs}_$seq',
            'supply_id': sid,
            'kind': 'batch_adjust',
            'delta_qty': applied,
            'resulting_stock': nextStock,
            'cost_impact_cup': 0,
            'batch_id': batchId,
            'note': 'Ajuste en tanda · T$batchNum',
            'created_at': nowMs + seq,
          });
          seq++;
        }
      }

      // Si ya se completó el control de calidad, sincronizar las unidades buenas y defectuosas.
      final qcRows = await txn.query(
        'quality_checks',
        where: 'batch_id = ?',
        whereArgs: [batchId],
        limit: 1,
      );
      if (qcRows.isNotEmpty) {
        final netUnitsDiff = newUnitsDelta - prevUnitsDelta;
        final netBurnedDiff = newBurnedUnits - prevBurnedUnits;
        if (netUnitsDiff != 0 || netBurnedDiff != 0) {
          final curGood = (qcRows.first['good_units']! as num).toInt();
          final curDef = (qcRows.first['defective_units']! as num).toInt();
          await txn.update(
            'quality_checks',
            {
              'good_units': (curGood + netUnitsDiff).clamp(1, 1 << 20),
              'defective_units': (curDef + netBurnedDiff).clamp(0, 1 << 20),
            },
            where: 'batch_id = ?',
            whereArgs: [batchId],
          );
        }
      }
      return true;
    });

    if (!found) return null;
    return fetchBatchDetail(batchId);
  }

  @override
  Future<BatchDetailDto?> recalculateBatchCost(String batchId) async {
    final current = await fetchBatchById(batchId);
    if (current == null) return null;

    await _database.transaction((txn) async {
      final ingRows = await txn.rawQuery(
        '''
        SELECT
          bi.id,
          bi.supply_id,
          bi.quantity,
          bi.unit,
          bi.frozen_unit_price_cup,
          s.buy_unit AS supply_buy_unit
        FROM batch_ingredients bi
        LEFT JOIN supplies s ON s.id = bi.supply_id
        WHERE bi.batch_id = ?
        ''',
        [batchId],
      );

      final supplyIds = ingRows
          .map((r) => r['supply_id'] as String?)
          .whereType<String>()
          .toSet()
          .toList();
      final convBySupply = <String, Map<String, double>>{};
      if (supplyIds.isNotEmpty) {
        final ph = List.filled(supplyIds.length, '?').join(',');
        final convRows = await txn.rawQuery(
          'SELECT supply_id, recipe_unit, units_per_buy_unit FROM supply_conversions WHERE supply_id IN ($ph)',
          supplyIds,
        );
        for (final c in convRows) {
          final sid = c['supply_id']! as String;
          convBySupply.putIfAbsent(sid, () => {})[c['recipe_unit']! as String] =
              (c['units_per_buy_unit']! as num).toDouble();
        }
      }

      var ingredientsBase = 0;
      for (final row in ingRows) {
        final sid = row['supply_id'] as String?;
        final recipeUnit = row['unit']! as String;
        final buyUnit =
            (row['supply_buy_unit'] as String?) ?? recipeUnit;
        final qty = (row['quantity']! as num).toDouble();
        final price = (row['frozen_unit_price_cup']! as num).toInt();
        final lineCost = SupplyCostMath.lineCostCup(
          quantity: qty,
          recipeUnit: recipeUnit,
          buyUnit: buyUnit,
          buyUnitPriceCup: price,
          customConversions: sid != null ? convBySupply[sid] : null,
        );
        ingredientsBase += lineCost;
        await txn.update(
          'batch_ingredients',
          {'line_cost_cup': lineCost},
          where: 'id = ?',
          whereArgs: [row['id']],
        );
      }

      final eventRows = await txn.query(
        'batch_events',
        columns: ['kind', 'cost_delta_cup'],
        where: 'batch_id = ?',
        whereArgs: [batchId],
      );
      var ingEventDelta = 0;
      var extEventDelta = 0;
      for (final ev in eventRows) {
        final delta = (ev['cost_delta_cup']! as num).toInt();
        if (ev['kind'] == 'extra_oven_min') {
          extEventDelta += delta;
        } else {
          ingEventDelta += delta;
        }
      }

      final extraRows = await txn.query(
        'batch_extra_costs',
        columns: ['amount_cup'],
        where: 'batch_id = ?',
        whereArgs: [batchId],
      );
      final extrasBase = extraRows.fold<int>(
        0,
        (sum, r) => sum + (r['amount_cup']! as num).toInt(),
      );

      final nextIng = (ingredientsBase + ingEventDelta).clamp(0, 1 << 30);
      final nextExt = (extrasBase + extEventDelta).clamp(0, 1 << 30);
      await txn.update(
        'batches',
        {
          'ingredients_cost_cup': nextIng,
          'extras_cost_cup': nextExt,
          'total_cost_cup': nextIng + nextExt,
        },
        where: 'id = ?',
        whereArgs: [batchId],
      );
    });

    return fetchBatchDetail(batchId);
  }
}
