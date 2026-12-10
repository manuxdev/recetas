import 'package:recetas/data/datasource/commerce/commerce_datasource.dart';
import 'package:recetas/data/datasource/local/datasources.dart';
import 'package:recetas/data/model/commerce/models.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/model/commerce/models.dart';
import 'package:sqflite/sqflite.dart';

/// Implementación SQLite de [CommerceDt] para ventas, entregas y cuadres.
class CommerceImplDt implements CommerceDt {
  CommerceImplDt(this._database);

  final LocalDatabaseDt _database;

  @override
  Future<List<SaleBatchOptionDto>> fetchSaleBatchesForProduct(
    String productId,
  ) async {
    final all = await _loadCompletedBatchesForProduct(_database.db, productId);
    return all.where((b) => b.availableAtHome > 0).toList();
  }

  Future<List<SaleBatchOptionDto>> _loadCompletedBatchesForProduct(
    DatabaseExecutor db,
    String productId,
  ) async {
    final rows = await db.rawQuery(
      '''
      SELECT
        b.id,
        b.batch_number,
        b.expected_units,
        b.total_cost_cup,
        b.started_at,
        b.completed_at,
        rv.code AS version_code,
        qc.good_units
      FROM batches b
      INNER JOIN recipe_versions rv ON rv.id = b.version_id
      LEFT JOIN quality_checks qc ON qc.batch_id = b.id
      WHERE b.product_id = ? AND b.status = 'completed'
      ORDER BY COALESCE(b.completed_at, b.started_at) ASC, b.started_at ASC
      ''',
      [productId],
    );

    final options = <SaleBatchOptionDto>[];
    for (final row in rows) {
      final batchId = row['id']! as String;
      final goodUnits =
          (row['good_units'] as num?)?.toInt() ??
          (row['expected_units']! as num).toInt();
      final totalCost = (row['total_cost_cup']! as num).toInt();
      final unitCost = BatchCostMath.unitCostCup(
        totalCostCup: totalCost,
        goodUnits: goodUnits,
      );

      final salesAgg = await db.rawQuery(
        'SELECT COALESCE(SUM(units_sold), 0) AS total FROM sales WHERE batch_id = ?',
        [batchId],
      );
      final delivAgg = await db.rawQuery(
        'SELECT COALESCE(SUM(units_delivered), 0) AS total FROM deliveries WHERE batch_id = ?',
        [batchId],
      );
      final retAgg = await db.rawQuery(
        '''
        SELECT COALESCE(SUM(s.units_returned), 0) AS total
        FROM settlements s
        INNER JOIN deliveries d ON d.id = s.delivery_id
        WHERE d.batch_id = ?
        ''',
        [batchId],
      );
      final lostAgg = await db.rawQuery(
        'SELECT COALESCE(SUM(units_lost), 0) AS total FROM losses WHERE batch_id = ? AND selling_point_id IS NULL',
        [batchId],
      );

      final directSold = (salesAgg.first['total']! as num).toInt();
      final delivered = (delivAgg.first['total']! as num).toInt();
      final returned = (retAgg.first['total']! as num).toInt();
      final homeLost = (lostAgg.first['total']! as num).toInt();
      final available =
          goodUnits - directSold - (delivered - returned) - homeLost;

      options.add(
        SaleBatchOptionDto(
          batchId: batchId,
          batchNumber: (row['batch_number']! as num).toInt(),
          versionCode: row['version_code']! as String,
          completedAtMs:
              (row['completed_at'] as num?)?.toInt() ??
              (row['started_at']! as num).toInt(),
          availableAtHome: available < 0 ? 0 : available,
          unitCostCup: unitCost,
          totalCostCup: totalCost,
          goodUnits: goodUnits,
        ),
      );
    }
    return options;
  }

  @override
  Future<RecordedSaleDto> insertQuickSale(QuickSaleDraftDto draft) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    return _database.transaction((txn) async {
      final prodRows = await txn.query(
        'products',
        columns: ['name'],
        where: 'id = ?',
        whereArgs: [draft.productId],
        limit: 1,
      );
      if (prodRows.isEmpty) {
        throw StateError('Producto no encontrado: ${draft.productId}');
      }
      final productName = prodRows.first['name']! as String;

      final allBatches = await _loadCompletedBatchesForProduct(
        txn,
        draft.productId,
      );
      if (allBatches.isEmpty) {
        throw StateError(
          'No hay tandas terminadas para vender de $productName.',
        );
      }

      // Orden FIFO con prioridad opcional si el usuario cambió la tanda inicial.
      final ordered = List<SaleBatchOptionDto>.from(allBatches);
      if (draft.preferredFirstBatchId != null) {
        final idx = ordered.indexWhere(
          (b) => b.batchId == draft.preferredFirstBatchId,
        );
        if (idx > 0) {
          final preferred = ordered.removeAt(idx);
          ordered.insert(0, preferred);
        }
      }

      final allocations = <(SaleBatchOptionDto batch, int units)>[];
      var remaining = draft.totalUnits;

      for (final batch in ordered) {
        if (remaining <= 0) break;
        if (batch.availableAtHome <= 0) continue;
        final take = remaining < batch.availableAtHome
            ? remaining
            : batch.availableAtHome;
        allocations.add((batch, take));
        remaining -= take;
      }

      // Si hay sobreventa por encima del stock registrado, asignar el excedente
      // a la tanda terminada más reciente para no bloquear la venta del día.
      if (remaining > 0) {
        final fallback = allBatches.last;
        final existingIdx = allocations.indexWhere(
          (a) => a.$1.batchId == fallback.batchId,
        );
        if (existingIdx >= 0) {
          final current = allocations[existingIdx];
          allocations[existingIdx] = (current.$1, current.$2 + remaining);
        } else {
          allocations.add((fallback, remaining));
        }
      }

      final saleIds = <String>[];
      final saleGroupId = 'sg_${draft.productId}_$nowMs';
      var amountRemaining = draft.totalAmountCup;
      var totalCost = 0;

      for (var i = 0; i < allocations.length; i++) {
        final (batch, units) = allocations[i];
        final isLast = i == allocations.length - 1;
        final partAmount = isLast
            ? amountRemaining
            : (draft.totalAmountCup * units / draft.totalUnits).round();
        amountRemaining -= partAmount;
        totalCost += BatchCostMath.proportionalCostCup(
          units: units,
          totalCostCup: batch.totalCostCup,
          goodUnits: batch.goodUnits,
        );

        final saleId = 'sale_${draft.productId}_${nowMs}_$i';
        saleIds.add(saleId);
        await txn.insert('sales', {
          'id': saleId,
          'sale_group_id': saleGroupId,
          'batch_id': batch.batchId,
          'product_id': draft.productId,
          'units_sold': units,
          'total_amount_cup': partAmount,
          'payment_method': draft.paymentMethodRaw,
          'sold_at': nowMs,
        });
      }

      return RecordedSaleDto(
        saleIds: saleIds,
        productId: draft.productId,
        productName: productName,
        unitsSold: draft.totalUnits,
        totalAmountCup: draft.totalAmountCup,
        profitCup: draft.totalAmountCup - totalCost,
      );
    });
  }

  @override
  Future<void> deleteSalesByIds(List<String> saleIds) async {
    if (saleIds.isEmpty) return;
    await _database.transaction((txn) async {
      for (final id in saleIds) {
        await txn.delete('sales', where: 'id = ?', whereArgs: [id]);
      }
    });
  }

  @override
  Future<List<SellingPointSummaryDto>> fetchSellingPointsWithSummary() async {
    return _loadSellingPointsWithSummary(_database.db);
  }

  Future<List<SellingPointSummaryDto>> _loadSellingPointsWithSummary(
    DatabaseExecutor db,
  ) async {
    final now = DateTime.now();
    final pointRows = await db.query('selling_points', orderBy: 'name ASC');
    final summaries = <SellingPointSummaryDto>[];

    for (final row in pointRows) {
      final point = SellingPointDto.fromMap(row);

      final delivRows = await db.rawQuery(
        '''
        SELECT
          d.id,
          d.product_id,
          d.units_delivered,
          d.delivered_at,
          p.name AS product_name,
          p.shelf_life_days,
          COALESCE((
            SELECT SUM(s.units_sold + s.units_lost + s.units_returned)
            FROM settlements s
            WHERE s.delivery_id = d.id
          ), 0) AS accounted,
          COALESCE((
            SELECT SUM(s.units_sold)
            FROM settlements s
            WHERE s.delivery_id = d.id
          ), 0) AS settled_sold
        FROM deliveries d
        INNER JOIN products p ON p.id = d.product_id
        WHERE d.selling_point_id = ?
        ORDER BY d.delivered_at DESC
        ''',
        [point.id],
      );

      var unitsThere = 0;
      var hasOldUnits = false;
      int? lastDeliveryAtMs;
      var totalHistDelivered = 0;
      var totalHistSold = 0;

      for (final d in delivRows) {
        final delivered = (d['units_delivered']! as num).toInt();
        final accounted = (d['accounted']! as num).toInt();
        final settledSold = (d['settled_sold']! as num).toInt();
        final deliveredAtMs = (d['delivered_at']! as num).toInt();
        lastDeliveryAtMs ??= deliveredAtMs;

        final remaining = delivered - accounted;
        if (remaining > 0) {
          unitsThere += remaining;
          final ageDays = now
              .difference(DateTime.fromMillisecondsSinceEpoch(deliveredAtMs))
              .inDays;
          final shelfLife = (d['shelf_life_days']! as num).toInt();
          if (ageDays >= shelfLife - 1) {
            hasOldUnits = true;
          }
        }

        if (accounted > 0) {
          totalHistDelivered += delivered;
          totalHistSold += settledSold;
        }
      }

      final owedRow = await db.rawQuery(
        '''
        SELECT
          COALESCE(SUM(expected_amount_cup - received_amount_cup), 0) AS owed,
          MAX(settled_at) AS last_settled_at
        FROM settlements
        WHERE selling_point_id = ?
        ''',
        [point.id],
      );
      final rawOwed = (owedRow.first['owed']! as num).toInt();
      final amountOwed = rawOwed < 0 ? 0 : rawOwed;
      final lastSettledAtMs = (owedRow.first['last_settled_at'] as num?)
          ?.toInt();

      final daysSinceLastDelivery = lastDeliveryAtMs != null
          ? now
                .difference(
                  DateTime.fromMillisecondsSinceEpoch(lastDeliveryAtMs),
                )
                .inDays
          : null;
      final lastClosedDaysAgo = lastSettledAtMs != null
          ? now
                .difference(
                  DateTime.fromMillisecondsSinceEpoch(lastSettledAtMs),
                )
                .inDays
          : null;

      final demandPercent = totalHistDelivered > 0
          ? ((totalHistSold / totalHistDelivered) * 100).round().clamp(0, 100)
          : (unitsThere == 0 ? 85 : 70);

      // Sugerencia basada en el último cuadre registrado para este lugar.
      String? sugProductId;
      String? sugProductName;
      int? sugUnits;
      int? lastSoldUnits;
      int? lastDeliveredUnits;

      final lastSettledRow = await db.rawQuery(
        '''
        SELECT
          s.units_sold,
          d.product_id,
          d.units_delivered,
          p.name AS product_name
        FROM settlements s
        INNER JOIN deliveries d ON d.id = s.delivery_id
        INNER JOIN products p ON p.id = d.product_id
        WHERE s.selling_point_id = ? AND s.units_sold > 0
        ORDER BY s.settled_at DESC
        LIMIT 1
        ''',
        [point.id],
      );
      if (lastSettledRow.isNotEmpty) {
        final sold = (lastSettledRow.first['units_sold']! as num).toInt();
        final deliv = (lastSettledRow.first['units_delivered']! as num).toInt();
        lastSoldUnits = sold;
        lastDeliveredUnits = deliv;
        sugProductId = lastSettledRow.first['product_id']! as String;
        sugProductName = lastSettledRow.first['product_name']! as String;
        final roundedTarget = (((sold - unitsThere + 4) ~/ 5) * 5).clamp(5, 50);
        sugUnits = roundedTarget;
      }

      summaries.add(
        SellingPointSummaryDto(
          point: point,
          unitsThere: unitsThere,
          amountOwedCup: amountOwed,
          hasOldUnits: hasOldUnits,
          daysSinceLastDelivery: daysSinceLastDelivery,
          demandPercent: demandPercent,
          suggestedProductId: sugProductId,
          suggestedProductName: sugProductName,
          suggestedUnits: sugUnits,
          lastSoldUnits: lastSoldUnits,
          lastDeliveredUnits: lastDeliveredUnits,
          lastClosedDaysAgo: lastClosedDaysAgo,
        ),
      );
    }

    // Mostrar primero los lugares con deuda o unidades viejas pendientes.
    summaries.sort((a, b) {
      final aPriority = (a.hasOldUnits ? 2 : 0) + (a.amountOwedCup > 0 ? 1 : 0);
      final bPriority = (b.hasOldUnits ? 2 : 0) + (b.amountOwedCup > 0 ? 1 : 0);
      return bPriority.compareTo(aPriority);
    });
    return summaries;
  }

  @override
  Future<List<PlaceProductOptionDto>> fetchPlaceProductOptions(
    String sellingPointId,
  ) async {
    final db = _database.db;
    final prodRows = await db.query(
      'products',
      orderBy: 'sort_order ASC, name ASC',
    );
    final options = <PlaceProductOptionDto>[];

    for (final row in prodRows) {
      final productId = row['id']! as String;
      final defaultPrice = (row['default_price_cup']! as num).toInt();

      final batches = await _loadCompletedBatchesForProduct(db, productId);
      final availableAtHome = batches.fold<int>(
        0,
        (sum, b) => sum + b.availableAtHome,
      );

      final placePrice = await _resolvePlacePriceCup(
        db,
        sellingPointId: sellingPointId,
        productId: productId,
        defaultPriceCup: defaultPrice,
      );

      options.add(
        PlaceProductOptionDto(
          productId: productId,
          productName: row['name']! as String,
          availableAtHome: availableAtHome,
          placeUnitPriceCup: placePrice,
        ),
      );
    }
    return options;
  }

  Future<int> _queryUnitsOnStreet(DatabaseExecutor db) async {
    final delivAgg = await db.rawQuery(
      'SELECT COALESCE(SUM(units_delivered), 0) AS total FROM deliveries',
    );
    final settledAgg = await db.rawQuery(
      'SELECT COALESCE(SUM(units_sold + units_lost + units_returned), 0) AS total FROM settlements',
    );
    final raw =
        (delivAgg.first['total']! as num).toInt() -
        (settledAgg.first['total']! as num).toInt();
    return raw < 0 ? 0 : raw;
  }

  @override
  Future<RecordedDeliveryResultDto> insertDelivery({
    required String sellingPointId,
    required List<DeliveryLineDraftDto> lines,
  }) async {
    final activeLines = lines.where((l) => l.units > 0).toList();
    if (activeLines.isEmpty) {
      throw ArgumentError('Debes indicar al menos una unidad para llevar.');
    }
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    return _database.transaction((txn) async {
      final pointRows = await txn.query(
        'selling_points',
        columns: ['name'],
        where: 'id = ?',
        whereArgs: [sellingPointId],
        limit: 1,
      );
      if (pointRows.isEmpty) {
        throw StateError('Lugar no encontrado: $sellingPointId');
      }
      final pointName = pointRows.first['name']! as String;
      final previousOnStreet = await _queryUnitsOnStreet(txn);
      final deliveryIds = <String>[];
      var totalDelivered = 0;

      for (var lineIdx = 0; lineIdx < activeLines.length; lineIdx++) {
        final line = activeLines[lineIdx];
        final batches = await _loadCompletedBatchesForProduct(
          txn,
          line.productId,
        );
        if (batches.isEmpty) {
          throw StateError(
            'No hay tandas terminadas disponibles para el producto ${line.productId}.',
          );
        }

        var remaining = line.units;
        var partIdx = 0;
        for (final batch in batches) {
          if (remaining <= 0) break;
          if (batch.availableAtHome <= 0) continue;
          final take = remaining < batch.availableAtHome
              ? remaining
              : batch.availableAtHome;
          final delId = 'del_${sellingPointId}_${nowMs}_${lineIdx}_$partIdx';
          deliveryIds.add(delId);
          await txn.insert('deliveries', {
            'id': delId,
            'selling_point_id': sellingPointId,
            'batch_id': batch.batchId,
            'product_id': line.productId,
            'units_delivered': take,
            'unit_price_cup': line.unitPriceCup,
            'delivered_at': nowMs,
          });
          totalDelivered += take;
          remaining -= take;
          partIdx++;
        }

        if (remaining > 0) {
          final fallback = batches.last;
          final delId =
              'del_${sellingPointId}_${nowMs}_${lineIdx}_extra_$partIdx';
          deliveryIds.add(delId);
          await txn.insert('deliveries', {
            'id': delId,
            'selling_point_id': sellingPointId,
            'batch_id': fallback.batchId,
            'product_id': line.productId,
            'units_delivered': remaining,
            'unit_price_cup': line.unitPriceCup,
            'delivered_at': nowMs,
          });
          totalDelivered += remaining;
        }
      }

      return RecordedDeliveryResultDto(
        deliveryIds: deliveryIds,
        sellingPointId: sellingPointId,
        sellingPointName: pointName,
        unitsDelivered: totalDelivered,
        previousUnitsOnStreet: previousOnStreet,
        newUnitsOnStreet: previousOnStreet + totalDelivered,
      );
    });
  }

  @override
  Future<SettlementContextDto?> fetchSettlementContext(
    String sellingPointId,
  ) async {
    final db = _database.db;
    final pointRows = await db.query(
      'selling_points',
      where: 'id = ?',
      whereArgs: [sellingPointId],
      limit: 1,
    );
    if (pointRows.isEmpty) return null;
    final point = SellingPointDto.fromMap(pointRows.first);

    final now = DateTime.now();
    final delivRows = await db.rawQuery(
      '''
      SELECT
        d.id,
        d.product_id,
        d.units_delivered,
        d.unit_price_cup,
        d.delivered_at,
        p.name AS product_name,
        COALESCE((
          SELECT SUM(s.units_sold + s.units_lost + s.units_returned)
          FROM settlements s
          WHERE s.delivery_id = d.id
        ), 0) AS accounted
      FROM deliveries d
      INNER JOIN products p ON p.id = d.product_id
      WHERE d.selling_point_id = ?
      ORDER BY d.delivered_at ASC
      ''',
      [sellingPointId],
    );

    final grouped = <String, _OpenGroupAccumulator>{};
    int? latestDeliveryMs;

    for (final row in delivRows) {
      final delivered = (row['units_delivered']! as num).toInt();
      final accounted = (row['accounted']! as num).toInt();
      final remaining = delivered - accounted;
      final deliveredAtMs = (row['delivered_at']! as num).toInt();
      if (latestDeliveryMs == null || deliveredAtMs > latestDeliveryMs) {
        latestDeliveryMs = deliveredAtMs;
      }
      if (remaining <= 0) continue;

      final productId = row['product_id']! as String;
      final ageDays = now
          .difference(DateTime.fromMillisecondsSinceEpoch(deliveredAtMs))
          .inDays;
      final acc = grouped.putIfAbsent(
        productId,
        () => _OpenGroupAccumulator(
          productId: productId,
          productName: row['product_name']! as String,
          unitPriceCup: (row['unit_price_cup']! as num).toInt(),
          oldestAgeDays: ageDays,
        ),
      );
      acc.unitsThere += remaining;
      acc.unitPriceCup = (row['unit_price_cup']! as num).toInt();
      if (ageDays > acc.oldestAgeDays) {
        acc.oldestAgeDays = ageDays;
      }
    }

    final owedRow = await db.rawQuery(
      'SELECT COALESCE(SUM(expected_amount_cup - received_amount_cup), 0) AS owed FROM settlements WHERE selling_point_id = ?',
      [sellingPointId],
    );
    final rawOwed = (owedRow.first['owed']! as num).toInt();

    return SettlementContextDto(
      point: point,
      products: grouped.values
          .map(
            (g) => OpenPlaceProductGroupDto(
              productId: g.productId,
              productName: g.productName,
              unitsThere: g.unitsThere,
              unitPriceCup: g.unitPriceCup,
              oldestDeliveryAgeDays: g.oldestAgeDays,
            ),
          )
          .toList(),
      priorOwedCup: rawOwed < 0 ? 0 : rawOwed,
      daysSinceLastDelivery: latestDeliveryMs != null
          ? now
                .difference(
                  DateTime.fromMillisecondsSinceEpoch(latestDeliveryMs),
                )
                .inDays
          : null,
    );
  }

  @override
  Future<ClosedSettlementResultDto> insertSettlement(
    CloseSettlementDraftDto draft,
  ) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    return _database.transaction((txn) async {
      final delivRows = await txn.rawQuery(
        '''
        SELECT
          d.id,
          d.product_id,
          d.units_delivered,
          d.unit_price_cup,
          COALESCE((
            SELECT SUM(s.units_sold + s.units_lost + s.units_returned)
            FROM settlements s
            WHERE s.delivery_id = d.id
          ), 0) AS accounted
        FROM deliveries d
        WHERE d.selling_point_id = ?
        ORDER BY d.delivered_at ASC
        ''',
        [draft.sellingPointId],
      );

      final openByProduct = <String, List<_OpenDeliverySlice>>{};
      for (final r in delivRows) {
        final delivered = (r['units_delivered']! as num).toInt();
        final accounted = (r['accounted']! as num).toInt();
        final rem = delivered - accounted;
        if (rem <= 0) continue;
        final pid = r['product_id']! as String;
        openByProduct
            .putIfAbsent(pid, () => [])
            .add(
              _OpenDeliverySlice(
                deliveryId: r['id']! as String,
                remaining: rem,
                unitPriceCup: (r['unit_price_cup']! as num).toInt(),
              ),
            );
      }

      final pendingInserts = <_PendingSettlementInsert>[];
      for (final line in draft.lines) {
        var soldLeft = line.unitsSold;
        var lostLeft = line.unitsLost;
        final slices = openByProduct[line.productId] ?? const [];

        for (final slice in slices) {
          if (soldLeft <= 0 && lostLeft <= 0) break;
          var cap = slice.remaining;
          final allocSold = soldLeft < cap ? soldLeft : cap;
          soldLeft -= allocSold;
          cap -= allocSold;

          final allocLost = lostLeft < cap ? lostLeft : cap;
          lostLeft -= allocLost;

          if (allocSold > 0 || allocLost > 0) {
            pendingInserts.add(
              _PendingSettlementInsert(
                deliveryId: slice.deliveryId,
                unitsSold: allocSold,
                unitsLost: allocLost,
                expectedCup: allocSold * slice.unitPriceCup,
              ),
            );
          }
        }
      }

      final settlementIds = <String>[];
      if (pendingInserts.isEmpty) {
        if (draft.receivedAmountCup > 0) {
          final id = 'set_${draft.sellingPointId}_${nowMs}_cash';
          settlementIds.add(id);
          await txn.insert('settlements', {
            'id': id,
            'selling_point_id': draft.sellingPointId,
            'delivery_id': null,
            'units_sold': 0,
            'units_lost': 0,
            'units_returned': 0,
            'expected_amount_cup': 0,
            'received_amount_cup': draft.receivedAmountCup,
            'settled_at': nowMs,
          });
        }
      } else {
        var cashRemaining = draft.receivedAmountCup;
        for (var i = 0; i < pendingInserts.length; i++) {
          final item = pendingInserts[i];
          final isLast = i == pendingInserts.length - 1;
          final allocatedCash = isLast
              ? cashRemaining
              : (cashRemaining < item.expectedCup
                    ? cashRemaining
                    : item.expectedCup);
          cashRemaining -= allocatedCash;

          final id = 'set_${draft.sellingPointId}_${nowMs}_$i';
          settlementIds.add(id);
          await txn.insert('settlements', {
            'id': id,
            'selling_point_id': draft.sellingPointId,
            'delivery_id': item.deliveryId,
            'units_sold': item.unitsSold,
            'units_lost': item.unitsLost,
            'units_returned': 0,
            'expected_amount_cup': item.expectedCup,
            'received_amount_cup': allocatedCash,
            'settled_at': nowMs,
          });
        }
      }

      // Recalcular unidades restantes y deuda pendiente actual de ese lugar.
      final postDeliv = await txn.rawQuery(
        '''
        SELECT
          COALESCE(SUM(d.units_delivered), 0) AS delivered,
          COALESCE((
            SELECT SUM(s.units_sold + s.units_lost + s.units_returned)
            FROM settlements s
            WHERE s.selling_point_id = ?
          ), 0) AS accounted
        FROM deliveries d
        WHERE d.selling_point_id = ?
        ''',
        [draft.sellingPointId, draft.sellingPointId],
      );
      final remainingThere =
          (postDeliv.first['delivered']! as num).toInt() -
          (postDeliv.first['accounted']! as num).toInt();

      final owedRow = await txn.rawQuery(
        'SELECT COALESCE(SUM(expected_amount_cup - received_amount_cup), 0) AS owed FROM settlements WHERE selling_point_id = ?',
        [draft.sellingPointId],
      );
      final rawOwed = (owedRow.first['owed']! as num).toInt();

      return ClosedSettlementResultDto(
        settlementIds: settlementIds,
        unitsRemainingThere: remainingThere < 0 ? 0 : remainingThere,
        remainingOwedCup: rawOwed < 0 ? 0 : rawOwed,
      );
    });
  }

  @override
  Future<SalesOverviewDto> fetchSalesOverview(SalesFeedPeriod period) async {
    final db = _database.db;
    final now = DateTime.now();
    final sinceMs = period == SalesFeedPeriod.today
        ? DateTime(now.year, now.month, now.day).millisecondsSinceEpoch
        : now.subtract(const Duration(days: 7)).millisecondsSinceEpoch;

    // Verificar si existen ventas o entregas registradas en general.
    final anySalesRow = await db.rawQuery('SELECT COUNT(*) AS cnt FROM sales');
    final anyDelivRow = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM deliveries',
    );
    final anySettleRow = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM settlements',
    );
    final hasAnyActivity =
        (anySalesRow.first['cnt']! as num).toInt() > 0 ||
        (anyDelivRow.first['cnt']! as num).toInt() > 0 ||
        (anySettleRow.first['cnt']! as num).toInt() > 0;

    // Calcular inventario disponible en casa por producto.
    final prodRows = await db.query(
      'products',
      orderBy: 'sort_order ASC, name ASC',
    );
    var totalHomeUnits = 0;
    String? primaryProdName;
    var primaryProdUnits = 0;
    for (final p in prodRows) {
      final pid = p['id']! as String;
      final batches = await _loadCompletedBatchesForProduct(db, pid);
      final avail = batches.fold<int>(0, (sum, b) => sum + b.availableAtHome);
      totalHomeUnits += avail;
      if (avail > primaryProdUnits) {
        primaryProdUnits = avail;
        primaryProdName = p['name']! as String;
      }
    }

    // Costos por tanda para ganancia real del período.
    final batchCostSpec = <String, ({int totalCost, int goodUnits})>{};
    final batchRows = await db.rawQuery('''
      SELECT b.id, b.total_cost_cup, b.expected_units, qc.good_units
      FROM batches b
      LEFT JOIN quality_checks qc ON qc.batch_id = b.id
    ''');
    for (final row in batchRows) {
      final total = (row['total_cost_cup']! as num).toInt();
      final good =
          (row['good_units'] as num?)?.toInt() ??
          (row['expected_units']! as num).toInt();
      batchCostSpec[row['id']! as String] = (totalCost: total, goodUnits: good);
    }

    int costForBatch(String? batchId, int units) {
      if (batchId == null || units <= 0) return 0;
      final spec = batchCostSpec[batchId];
      if (spec == null) return 0;
      return BatchCostMath.proportionalCostCup(
        units: units,
        totalCostCup: spec.totalCost,
        goodUnits: spec.goodUnits,
      );
    }

    final items = <SalesActivityItemDto>[];
    var moneyIn = 0;
    var unitsSold = 0;
    var profit = 0;

    // 1) Ventas directas en casa agrupadas por sale_group_id (simple FIFO o venta mixta)
    final saleRows = await db.rawQuery(
      '''
      SELECT s.*, p.name AS product_name
      FROM sales s
      INNER JOIN products p ON p.id = s.product_id
      WHERE s.sold_at >= ?
      ORDER BY s.sold_at DESC
      ''',
      [sinceMs],
    );
    final groupedSales = <String, _SaleFeedGroup>{};
    for (final r in saleRows) {
      final units = (r['units_sold']! as num).toInt();
      final amount = (r['total_amount_cup']! as num).toInt();
      final saleCost = costForBatch(r['batch_id']! as String, units);
      final method = (r['payment_method']! as String) == 'transfer'
          ? PaymentMethod.transfer
          : PaymentMethod.cash;

      moneyIn += amount;
      unitsSold += units;
      profit += amount - saleCost;

      final groupId = (r['sale_group_id'] as String?) ?? (r['id']! as String);
      final prodName = r['product_name']! as String;
      final soldAtMs = (r['sold_at']! as num).toInt();
      final group = groupedSales.putIfAbsent(
        groupId,
        () => _SaleFeedGroup(
          groupId: groupId,
          paymentMethod: method,
          timestampMs: soldAtMs,
        ),
      );
      group.totalUnits += units;
      group.totalAmountCup += amount;
      if (soldAtMs > group.timestampMs) {
        group.timestampMs = soldAtMs;
      }
      group.productNames.add(prodName);
    }

    for (final g in groupedSales.values) {
      final payText = g.paymentMethod == PaymentMethod.transfer
          ? 'transferencia'
          : 'efectivo';
      final isMixed = g.productNames.length > 1;
      final title = isMixed
          ? 'Venta mixta · ${g.totalUnits} u'
          : '${g.totalUnits} ${g.productNames.first.toLowerCase()}';
      final subtitle = isMixed
          ? '${g.productNames.join(', ')} · $payText'
          : 'En casa · $payText';
      items.add(
        SalesActivityItemDto(
          id: g.groupId,
          kind: SalesActivityKind.homeSale,
          title: title,
          subtitle: subtitle,
          amountCup: g.totalAmountCup,
          timestampMs: g.timestampMs,
          paymentMethod: g.paymentMethod,
        ),
      );
    }

    // 2) Cuadres en lugares
    final settleRows = await db.rawQuery(
      '''
      SELECT
        s.*,
        sp.name AS point_name,
        d.batch_id,
        p.name AS product_name
      FROM settlements s
      INNER JOIN selling_points sp ON sp.id = s.selling_point_id
      LEFT JOIN deliveries d ON d.id = s.delivery_id
      LEFT JOIN products p ON p.id = d.product_id
      WHERE s.settled_at >= ?
      ORDER BY s.settled_at DESC
      ''',
      [sinceMs],
    );
    for (final r in settleRows) {
      final sUnits = (r['units_sold']! as num).toInt();
      final lUnits = (r['units_lost']! as num).toInt();
      final expected = (r['expected_amount_cup']! as num).toInt();
      final received = (r['received_amount_cup']! as num).toInt();
      // Ignorar movimientos de recogida sin venta ni cobro (S65), cuya pérdida ya vive en losses.
      if (sUnits == 0 && received == 0) continue;
      final batchId = r['batch_id'] as String?;

      moneyIn += received;
      unitsSold += sUnits;
      profit += expected - costForBatch(batchId, sUnits + lUnits);

      final pointName = r['point_name']! as String;
      final prodName = (r['product_name'] as String?)?.toLowerCase();
      final title = sUnits > 0 && prodName != null
          ? 'Cuadre · $sUnits $prodName'
          : 'Cobro · $pointName';

      items.add(
        SalesActivityItemDto(
          id: r['id']! as String,
          kind: SalesActivityKind.settlement,
          title: title,
          subtitle: pointName,
          amountCup: received,
          timestampMs: (r['settled_at']! as num).toInt(),
        ),
      );
    }

    // 3) Pérdidas directas
    final lossRows = await db.rawQuery(
      '''
      SELECT l.*, p.name AS product_name
      FROM losses l
      INNER JOIN products p ON p.id = l.product_id
      WHERE l.recorded_at >= ?
      ORDER BY l.recorded_at DESC
      ''',
      [sinceMs],
    );
    for (final r in lossRows) {
      final units = (r['units_lost']! as num).toInt();
      final lossCost = costForBatch(r['batch_id']! as String, units);
      profit -= lossCost;

      final prodName = (r['product_name']! as String).toLowerCase();
      final reason = r['reason']! as String;
      items.add(
        SalesActivityItemDto(
          id: r['id']! as String,
          kind: SalesActivityKind.loss,
          title: '$units $prodName',
          subtitle: 'Pérdida · $reason',
          amountCup: -lossCost,
          timestampMs: (r['recorded_at']! as num).toInt(),
        ),
      );
    }

    items.sort((a, b) => b.timestampMs.compareTo(a.timestampMs));

    final points = await _loadSellingPointsWithSummary(db);
    var onStreet = 0;
    var owed = 0;
    var alerts = 0;
    for (final sp in points) {
      onStreet += sp.unitsThere;
      owed += sp.amountOwedCup;
      if (sp.hasOldUnits || sp.amountOwedCup > 0) {
        alerts++;
      }
    }

    return SalesOverviewDto(
      period: period,
      hasAnySalesOrDeliveries: hasAnyActivity,
      totalHomeUnitsAvailable: totalHomeUnits,
      primaryHomeProductName: primaryProdName,
      primaryHomeProductUnits: primaryProdUnits,
      moneyInCup: moneyIn,
      unitsSold: unitsSold,
      profitCup: profit,
      placesCount: points.length,
      unitsOnStreet: onStreet,
      amountOwedCup: owed,
      placesAlertCount: alerts,
      sellingPoints: points,
      items: items,
    );
  }

  Future<int> _resolvePlacePriceCup(
    DatabaseExecutor db, {
    required String sellingPointId,
    required String productId,
    required int defaultPriceCup,
  }) async {
    final customRow = await db.query(
      'selling_point_prices',
      columns: ['unit_price_cup'],
      where: 'selling_point_id = ? AND product_id = ?',
      whereArgs: [sellingPointId, productId],
      limit: 1,
    );
    if (customRow.isNotEmpty) {
      return (customRow.first['unit_price_cup']! as num).toInt();
    }

    final lastDelivRow = await db.query(
      'deliveries',
      columns: ['unit_price_cup'],
      where: 'selling_point_id = ? AND product_id = ?',
      whereArgs: [sellingPointId, productId],
      orderBy: 'delivered_at DESC',
      limit: 1,
    );
    if (lastDelivRow.isNotEmpty) {
      return (lastDelivRow.first['unit_price_cup']! as num).toInt();
    }

    return defaultPriceCup;
  }

  @override
  Future<SellingPointEditDataDto> fetchSellingPointEditData(
    String? sellingPointId,
  ) async {
    final db = _database.db;
    SellingPointDto? point;
    if (sellingPointId != null) {
      final pointRows = await db.query(
        'selling_points',
        where: 'id = ?',
        whereArgs: [sellingPointId],
        limit: 1,
      );
      if (pointRows.isNotEmpty) {
        point = SellingPointDto.fromMap(pointRows.first);
      }
    }

    final prodRows = await db.query(
      'products',
      orderBy: 'sort_order ASC, name ASC',
    );
    final prices = <PlaceProductPriceDto>[];
    for (final row in prodRows) {
      final productId = row['id']! as String;
      final homePrice = (row['default_price_cup']! as num).toInt();
      final placePrice = point == null
          ? homePrice
          : await _resolvePlacePriceCup(
              db,
              sellingPointId: point.id,
              productId: productId,
              defaultPriceCup: homePrice,
            );
      prices.add(
        PlaceProductPriceDto(
          productId: productId,
          productName: row['name']! as String,
          homePriceCup: homePrice,
          placePriceCup: placePrice,
        ),
      );
    }

    return SellingPointEditDataDto(point: point, productPrices: prices);
  }

  @override
  Future<SellingPointDto> upsertSellingPoint(SellingPointDraftDto draft) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final cleanName = draft.name.trim();
    final cleanPhone = (draft.phone != null && draft.phone!.trim().isNotEmpty)
        ? draft.phone!.trim()
        : null;
    final cleanIcon = draft.iconKey.trim().isEmpty
        ? 'storefront'
        : draft.iconKey.trim();

    late final String pointId;
    await _database.transaction((txn) async {
      if (draft.id == null) {
        pointId = 'sp_$nowMs';
        await txn.insert('selling_points', {
          'id': pointId,
          'name': cleanName,
          'icon_key': cleanIcon,
          'phone': cleanPhone,
          'pays_on_delivery': draft.paysOnDelivery ? 1 : 0,
        });
      } else {
        pointId = draft.id!;
        final updated = await txn.update(
          'selling_points',
          {
            'name': cleanName,
            'icon_key': cleanIcon,
            'phone': cleanPhone,
            'pays_on_delivery': draft.paysOnDelivery ? 1 : 0,
          },
          where: 'id = ?',
          whereArgs: [pointId],
        );
        if (updated == 0) {
          throw StateError('Lugar no encontrado: $pointId');
        }
        await txn.delete(
          'selling_point_prices',
          where: 'selling_point_id = ?',
          whereArgs: [pointId],
        );
      }

      for (final entry in draft.productPrices.entries) {
        await txn.insert('selling_point_prices', {
          'selling_point_id': pointId,
          'product_id': entry.key,
          'unit_price_cup': entry.value,
        });
      }
    });

    final rows = await _database.db.query(
      'selling_points',
      where: 'id = ?',
      whereArgs: [pointId],
      limit: 1,
    );
    return SellingPointDto.fromMap(rows.first);
  }

  @override
  Future<PlaceDetailDto?> fetchPlaceDetail(String sellingPointId) async {
    final db = _database.db;
    final summaries = await _loadSellingPointsWithSummary(db);
    final matchIndex = summaries.indexWhere(
      (s) => s.point.id == sellingPointId,
    );
    if (matchIndex < 0) return null;
    final summary = summaries[matchIndex];

    final now = DateTime.now();
    final since30dMs = now
        .subtract(const Duration(days: 30))
        .millisecondsSinceEpoch;

    // Ingreso cobrado y ganancia real de los últimos 30 días en este lugar.
    final monthRows = await db.rawQuery(
      '''
      SELECT
        s.units_sold,
        s.units_lost,
        s.received_amount_cup,
        b.total_cost_cup,
        b.expected_units,
        qc.good_units
      FROM settlements s
      LEFT JOIN deliveries d ON d.id = s.delivery_id
      LEFT JOIN batches b ON b.id = d.batch_id
      LEFT JOIN quality_checks qc ON qc.batch_id = b.id
      WHERE s.selling_point_id = ? AND s.settled_at >= ?
      ''',
      [sellingPointId, since30dMs],
    );

    var monthRevenue = 0;
    var monthSoldCost = 0;
    for (final row in monthRows) {
      monthRevenue += (row['received_amount_cup']! as num).toInt();
      final sold = (row['units_sold']! as num).toInt();
      final totalCost = (row['total_cost_cup'] as num?)?.toInt();
      final goodUnits =
          (row['good_units'] as num?)?.toInt() ??
          (row['expected_units'] as num?)?.toInt();
      if (totalCost != null && goodUnits != null && goodUnits > 0) {
        monthSoldCost += BatchCostMath.proportionalCostCup(
          units: sold,
          totalCostCup: totalCost,
          goodUnits: goodUnits,
        );
      }
    }
    final monthProfit = monthRevenue - monthSoldCost;

    // Unidades actualmente en este lugar con edad frente a vida útil.
    final openRows = await db.rawQuery(
      '''
      SELECT
        d.product_id,
        d.units_delivered,
        d.unit_price_cup,
        d.delivered_at,
        p.name AS product_name,
        p.shelf_life_days,
        b.total_cost_cup,
        b.expected_units,
        qc.good_units,
        COALESCE((
          SELECT SUM(s.units_sold + s.units_lost + s.units_returned)
          FROM settlements s
          WHERE s.delivery_id = d.id
        ), 0) AS accounted
      FROM deliveries d
      INNER JOIN products p ON p.id = d.product_id
      INNER JOIN batches b ON b.id = d.batch_id
      LEFT JOIN quality_checks qc ON qc.batch_id = b.id
      WHERE d.selling_point_id = ?
      ORDER BY d.delivered_at ASC
      ''',
      [sellingPointId],
    );

    final unitGroups = <String, _PlaceUnitAccumulator>{};
    for (final r in openRows) {
      final delivered = (r['units_delivered']! as num).toInt();
      final accounted = (r['accounted']! as num).toInt();
      final remaining = delivered - accounted;
      if (remaining <= 0) continue;

      final productId = r['product_id']! as String;
      final deliveredAtMs = (r['delivered_at']! as num).toInt();
      final ageDays = now
          .difference(DateTime.fromMillisecondsSinceEpoch(deliveredAtMs))
          .inDays;
      final totalCost = (r['total_cost_cup']! as num).toInt();
      final goodUnits =
          (r['good_units'] as num?)?.toInt() ??
          (r['expected_units']! as num).toInt();
      final remainingCost = BatchCostMath.proportionalCostCup(
        units: remaining,
        totalCostCup: totalCost,
        goodUnits: goodUnits,
      );

      final acc = unitGroups.putIfAbsent(
        productId,
        () => _PlaceUnitAccumulator(
          productId: productId,
          productName: r['product_name']! as String,
          shelfLifeDays: (r['shelf_life_days']! as num).toInt(),
          unitPriceCup: (r['unit_price_cup']! as num).toInt(),
          oldestAgeDays: ageDays,
        ),
      );
      acc.unitsThere += remaining;
      acc.totalCostCup += remainingCost;
      acc.unitPriceCup = (r['unit_price_cup']! as num).toInt();
      if (ageDays > acc.oldestAgeDays) {
        acc.oldestAgeDays = ageDays;
      }
    }

    final currentUnits = unitGroups.values
        .map(
          (g) => PlaceUnitStatusDto(
            productId: g.productId,
            productName: g.productName,
            unitsThere: g.unitsThere,
            oldestAgeDays: g.oldestAgeDays,
            shelfLifeDays: g.shelfLifeDays,
            unitPriceCup: g.unitPriceCup,
            unitCostCup: g.unitsThere > 0
                ? (g.totalCostCup / g.unitsThere).round()
                : 0,
          ),
        )
        .toList();

    // Historial agrupado por instante de cuadre/devolución.
    final histRows = await db.rawQuery(
      '''
      SELECT
        settled_at,
        COALESCE(SUM(units_sold), 0) AS sold,
        COALESCE(SUM(units_lost), 0) AS lost,
        COALESCE(SUM(units_returned), 0) AS returned,
        COALESCE(SUM(expected_amount_cup), 0) AS expected_cup,
        COALESCE(SUM(received_amount_cup), 0) AS received_cup
      FROM settlements
      WHERE selling_point_id = ?
      GROUP BY settled_at
      ORDER BY settled_at DESC
      ''',
      [sellingPointId],
    );

    final history = histRows
        .map(
          (r) => PlaceSettlementHistoryEntryDto(
            settledAtMs: (r['settled_at']! as num).toInt(),
            unitsSold: (r['sold']! as num).toInt(),
            unitsLost: (r['lost']! as num).toInt(),
            unitsReturned: (r['returned']! as num).toInt(),
            expectedAmountCup: (r['expected_cup']! as num).toInt(),
            receivedAmountCup: (r['received_cup']! as num).toInt(),
          ),
        )
        .toList();

    return PlaceDetailDto(
      summary: summary,
      monthProfitCup: monthProfit,
      monthRevenueCup: monthRevenue,
      currentUnits: currentUnits,
      settlementHistory: history,
    );
  }

  @override
  Future<RecordedPlaceReturnDto> insertPlaceReturn(
    PlaceReturnDraftDto draft,
  ) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    return _database.transaction((txn) async {
      final delivRows = await txn.rawQuery(
        '''
        SELECT
          d.id,
          d.product_id,
          d.batch_id,
          d.units_delivered,
          d.unit_price_cup,
          b.total_cost_cup,
          b.expected_units,
          qc.good_units,
          COALESCE((
            SELECT SUM(s.units_sold + s.units_lost + s.units_returned)
            FROM settlements s
            WHERE s.delivery_id = d.id
          ), 0) AS accounted
        FROM deliveries d
        INNER JOIN batches b ON b.id = d.batch_id
        LEFT JOIN quality_checks qc ON qc.batch_id = b.id
        WHERE d.selling_point_id = ?
        ORDER BY d.delivered_at ASC
        ''',
        [draft.sellingPointId],
      );

      final openByProduct = <String, List<_OpenReturnSlice>>{};
      for (final r in delivRows) {
        final delivered = (r['units_delivered']! as num).toInt();
        final accounted = (r['accounted']! as num).toInt();
        final rem = delivered - accounted;
        if (rem <= 0) continue;

        final totalCost = (r['total_cost_cup']! as num).toInt();
        final goodUnits =
            (r['good_units'] as num?)?.toInt() ??
            (r['expected_units']! as num).toInt();
        final unitCost = BatchCostMath.unitCostCup(
          totalCostCup: totalCost,
          goodUnits: goodUnits,
        );

        openByProduct
            .putIfAbsent(r['product_id']! as String, () => [])
            .add(
              _OpenReturnSlice(
                deliveryId: r['id']! as String,
                batchId: r['batch_id']! as String,
                remaining: rem,
                unitCostCup: unitCost,
                batchTotalCostCup: totalCost,
                batchGoodUnits: goodUnits,
              ),
            );
      }

      var totalReturned = 0;
      var totalLost = 0;
      var lossCost = 0;
      var seq = 0;

      for (final line in draft.lines) {
        if (line.unitsReturned <= 0 && line.unitsLost <= 0) continue;
        var retLeft = line.unitsReturned;
        var lostLeft = line.unitsLost;
        final slices = openByProduct[line.productId] ?? const [];

        for (final slice in slices) {
          if (retLeft <= 0 && lostLeft <= 0) break;
          var cap = slice.remaining;

          final allocReturn = retLeft < cap ? retLeft : cap;
          retLeft -= allocReturn;
          cap -= allocReturn;

          final allocLost = lostLeft < cap ? lostLeft : cap;
          lostLeft -= allocLost;

          if (allocReturn > 0 || allocLost > 0) {
            await txn.insert('settlements', {
              'id': 'ret_${draft.sellingPointId}_${nowMs}_$seq',
              'selling_point_id': draft.sellingPointId,
              'delivery_id': slice.deliveryId,
              'units_sold': 0,
              'units_lost': allocLost,
              'units_returned': allocReturn,
              'expected_amount_cup': 0,
              'received_amount_cup': 0,
              'settled_at': nowMs,
            });
            totalReturned += allocReturn;

            if (allocLost > 0) {
              await txn.insert('losses', {
                'id': 'loss_sp_${draft.sellingPointId}_${nowMs}_$seq',
                'batch_id': slice.batchId,
                'product_id': line.productId,
                'selling_point_id': draft.sellingPointId,
                'units_lost': allocLost,
                'reason': 'expired_at_place',
                'recorded_at': nowMs,
              });
              totalLost += allocLost;
              lossCost += BatchCostMath.proportionalCostCup(
                units: allocLost,
                totalCostCup: slice.batchTotalCostCup,
                goodUnits: slice.batchGoodUnits,
              );
            }
            seq++;
          }
        }
      }

      return RecordedPlaceReturnDto(
        totalReturnedUnits: totalReturned,
        totalLostUnits: totalLost,
        lossCostCup: lossCost,
      );
    });
  }

  @override
  Future<RecordedMixedSaleDto> insertMixedSale(MixedSaleDraftDto draft) async {
    final activeLines = draft.lines.where((l) => l.units > 0).toList();
    if (activeLines.isEmpty) {
      throw ArgumentError('Debes incluir al menos un producto con unidades.');
    }
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final saleGroupId = 'sg_mix_$nowMs';

    return _database.transaction((txn) async {
      final saleIds = <String>[];
      var totalUnits = 0;
      var totalAmount = 0;
      var totalCost = 0;
      var seq = 0;

      for (final line in activeLines) {
        final batches = await _loadCompletedBatchesForProduct(
          txn,
          line.productId,
        );
        if (batches.isEmpty) {
          throw StateError(
            'No hay tandas terminadas disponibles para el producto ${line.productId}.',
          );
        }

        final allocations = <(SaleBatchOptionDto batch, int units)>[];
        var remaining = line.units;
        for (final batch in batches) {
          if (remaining <= 0) break;
          if (batch.availableAtHome <= 0) continue;
          final take = remaining < batch.availableAtHome
              ? remaining
              : batch.availableAtHome;
          allocations.add((batch, take));
          remaining -= take;
        }

        if (remaining > 0) {
          final fallback = batches.last;
          final existingIdx = allocations.indexWhere(
            (a) => a.$1.batchId == fallback.batchId,
          );
          if (existingIdx >= 0) {
            final cur = allocations[existingIdx];
            allocations[existingIdx] = (cur.$1, cur.$2 + remaining);
          } else {
            allocations.add((fallback, remaining));
          }
        }

        var lineAmountRem = line.amountCup;
        for (var i = 0; i < allocations.length; i++) {
          final (batch, units) = allocations[i];
          final isLast = i == allocations.length - 1;
          final partAmount = isLast
              ? lineAmountRem
              : (line.amountCup * units / line.units).round();
          lineAmountRem -= partAmount;
          totalCost += BatchCostMath.proportionalCostCup(
            units: units,
            totalCostCup: batch.totalCostCup,
            goodUnits: batch.goodUnits,
          );
          totalUnits += units;
          totalAmount += partAmount;

          final saleId = 'sale_mix_${nowMs}_$seq';
          seq++;
          saleIds.add(saleId);
          await txn.insert('sales', {
            'id': saleId,
            'sale_group_id': saleGroupId,
            'batch_id': batch.batchId,
            'product_id': line.productId,
            'units_sold': units,
            'total_amount_cup': partAmount,
            'payment_method': draft.paymentMethodRaw,
            'sold_at': nowMs,
          });
        }
      }

      return RecordedMixedSaleDto(
        saleGroupId: saleGroupId,
        saleIds: saleIds,
        totalUnits: totalUnits,
        totalAmountCup: totalAmount,
        profitCup: totalAmount - totalCost,
        productCount: activeLines.length,
      );
    });
  }

  @override
  Future<SaleDetailDto?> fetchSaleDetail(String saleOrGroupId) async {
    final db = _database.db;
    final rows = await db.rawQuery(
      '''
      SELECT
        s.id,
        s.sale_group_id,
        s.batch_id,
        s.product_id,
        s.units_sold,
        s.total_amount_cup,
        s.payment_method,
        s.sold_at,
        p.name AS product_name,
        b.batch_number,
        b.total_cost_cup,
        b.expected_units,
        b.started_at AS batch_started_at,
        rv.code AS version_code,
        qc.good_units
      FROM sales s
      INNER JOIN products p ON p.id = s.product_id
      INNER JOIN batches b ON b.id = s.batch_id
      INNER JOIN recipe_versions rv ON rv.id = b.version_id
      LEFT JOIN quality_checks qc ON qc.batch_id = b.id
      WHERE s.sale_group_id = ? OR s.id = ?
      ORDER BY p.sort_order ASC, b.batch_number ASC
      ''',
      [saleOrGroupId, saleOrGroupId],
    );
    if (rows.isEmpty) return null;

    final canonicalGroupId =
        (rows.first['sale_group_id'] as String?) ??
        (rows.first['id']! as String);
    final soldAtMs = (rows.first['sold_at']! as num).toInt();
    final payRaw = rows.first['payment_method']! as String;

    final byProduct = <String, _SaleDetailLineAccumulator>{};
    final allIds = <String>[];
    var totalUnits = 0;
    var totalAmount = 0;
    var totalCost = 0;

    for (final r in rows) {
      final saleId = r['id']! as String;
      allIds.add(saleId);
      final pid = r['product_id']! as String;
      final units = (r['units_sold']! as num).toInt();
      final amount = (r['total_amount_cup']! as num).toInt();
      final batchTotalCost = (r['total_cost_cup']! as num).toInt();
      final goodUnits =
          (r['good_units'] as num?)?.toInt() ??
          (r['expected_units']! as num).toInt();
      final unitCost = BatchCostMath.unitCostCup(
        totalCostCup: batchTotalCost,
        goodUnits: goodUnits,
      );
      final sliceCost = BatchCostMath.proportionalCostCup(
        units: units,
        totalCostCup: batchTotalCost,
        goodUnits: goodUnits,
      );

      totalUnits += units;
      totalAmount += amount;
      totalCost += sliceCost;

      final acc = byProduct.putIfAbsent(
        pid,
        () => _SaleDetailLineAccumulator(
          productId: pid,
          productName: r['product_name']! as String,
        ),
      );
      acc.units += units;
      acc.totalAmountCup += amount;
      acc.totalCostCup += sliceCost;
      acc.slices.add(
        SaleBatchSliceDto(
          saleId: saleId,
          batchId: r['batch_id']! as String,
          batchNumber: (r['batch_number']! as num).toInt(),
          versionCode: r['version_code']! as String,
          units: units,
          amountCup: amount,
          unitCostCup: unitCost,
          batchStartedAtMs: (r['batch_started_at']! as num).toInt(),
        ),
      );
    }

    final lines = byProduct.values
        .map(
          (g) => SaleProductLineDetailDto(
            productId: g.productId,
            productName: g.productName,
            units: g.units,
            totalAmountCup: g.totalAmountCup,
            totalCostCup: g.totalCostCup,
            slices: g.slices,
          ),
        )
        .toList();

    return SaleDetailDto(
      saleGroupId: canonicalGroupId,
      isMixed: lines.length > 1,
      soldAtMs: soldAtMs,
      paymentMethodRaw: payRaw,
      totalUnits: totalUnits,
      totalAmountCup: totalAmount,
      totalCostCup: totalCost,
      lines: lines,
      allSaleIds: allIds,
    );
  }

  @override
  Future<SaleDetailDto?> updateSingleProductSale(
    UpdateSaleDraftDto draft,
  ) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final updatedGroupId = await _database.transaction((txn) async {
      final existing = await txn.query(
        'sales',
        where: 'sale_group_id = ? OR id = ?',
        whereArgs: [draft.saleGroupId, draft.saleGroupId],
      );
      if (existing.isEmpty) return null;

      final soldAtMs = (existing.first['sold_at']! as num).toInt();
      final canonicalGroupId =
          (existing.first['sale_group_id'] as String?) ?? draft.saleGroupId;

      for (final row in existing) {
        await txn.delete('sales', where: 'id = ?', whereArgs: [row['id']]);
      }

      final batches = await _loadCompletedBatchesForProduct(
        txn,
        draft.productId,
      );
      if (batches.isEmpty) {
        throw StateError('No hay tandas terminadas para actualizar la venta.');
      }

      final allocations = <(SaleBatchOptionDto batch, int units)>[];
      var remaining = draft.newUnits;
      for (final batch in batches) {
        if (remaining <= 0) break;
        if (batch.availableAtHome <= 0) continue;
        final take = remaining < batch.availableAtHome
            ? remaining
            : batch.availableAtHome;
        allocations.add((batch, take));
        remaining -= take;
      }
      if (remaining > 0) {
        final fallback = batches.last;
        final existingIdx = allocations.indexWhere(
          (a) => a.$1.batchId == fallback.batchId,
        );
        if (existingIdx >= 0) {
          final cur = allocations[existingIdx];
          allocations[existingIdx] = (cur.$1, cur.$2 + remaining);
        } else {
          allocations.add((fallback, remaining));
        }
      }

      var amountRem = draft.newTotalAmountCup;
      for (var i = 0; i < allocations.length; i++) {
        final (batch, units) = allocations[i];
        final isLast = i == allocations.length - 1;
        final partAmount = isLast
            ? amountRem
            : (draft.newTotalAmountCup * units / draft.newUnits).round();
        amountRem -= partAmount;

        await txn.insert('sales', {
          'id': 'sale_ed_${draft.productId}_${nowMs}_$i',
          'sale_group_id': canonicalGroupId,
          'batch_id': batch.batchId,
          'product_id': draft.productId,
          'units_sold': units,
          'total_amount_cup': partAmount,
          'payment_method': draft.paymentMethodRaw,
          'sold_at': soldAtMs,
        });
      }
      return canonicalGroupId;
    });

    if (updatedGroupId == null) return null;
    return fetchSaleDetail(updatedGroupId);
  }

  @override
  Future<List<SaleRowBackupDto>> deleteSaleGroup(String saleGroupId) async {
    return _database.transaction((txn) async {
      final rows = await txn.query(
        'sales',
        where: 'sale_group_id = ? OR id = ?',
        whereArgs: [saleGroupId, saleGroupId],
      );
      final backups = rows.map(SaleRowBackupDto.fromMap).toList();
      for (final row in rows) {
        await txn.delete('sales', where: 'id = ?', whereArgs: [row['id']]);
      }
      return backups;
    });
  }

  @override
  Future<void> restoreSaleRows(List<SaleRowBackupDto> rows) async {
    if (rows.isEmpty) return;
    await _database.transaction((txn) async {
      for (final row in rows) {
        await txn.insert('sales', {
          'id': row.id,
          'sale_group_id': row.saleGroupId,
          'batch_id': row.batchId,
          'product_id': row.productId,
          'units_sold': row.unitsSold,
          'total_amount_cup': row.totalAmountCup,
          'payment_method': row.paymentMethodRaw,
          'sold_at': row.soldAtMs,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  @override
  Future<LossContextDto> fetchLossContext() async {
    final db = _database.db;
    final now = DateTime.now();

    final prodRows = await db.query(
      'products',
      orderBy: 'sort_order ASC, name ASC',
    );
    final homeProducts = <LossProductStockDto>[];

    for (final p in prodRows) {
      final pid = p['id']! as String;
      final shelfLife = (p['shelf_life_days']! as num).toInt();
      final batches = await _loadCompletedBatchesForProduct(db, pid);
      final withStock = batches.where((b) => b.availableAtHome > 0).toList();
      final avail = withStock.fold<int>(0, (s, b) => s + b.availableAtHome);
      final oldest = withStock.isNotEmpty
          ? withStock.first
          : (batches.isNotEmpty ? batches.last : null);
      final ageDays = oldest != null
          ? now
                .difference(
                  DateTime.fromMillisecondsSinceEpoch(oldest.completedAtMs),
                )
                .inDays
          : null;
      homeProducts.add(
        LossProductStockDto(
          productId: pid,
          productName: p['name']! as String,
          availableUnits: avail,
          unitCostCup: oldest?.unitCostCup ?? 0,
          oldestBatchNumber: oldest?.batchNumber,
          oldestAgeDays: ageDays,
          shelfLifeDays: shelfLife,
        ),
      );
    }

    final pointRows = await db.query('selling_points', orderBy: 'name ASC');
    final places = pointRows.map(SellingPointDto.fromMap).toList();
    final placeProductsByPointId = <String, List<LossProductStockDto>>{};

    for (final point in places) {
      final delivRows = await db.rawQuery(
        '''
        SELECT
          d.id,
          d.product_id,
          d.units_delivered,
          d.delivered_at,
          b.batch_number,
          b.total_cost_cup,
          b.expected_units,
          qc.good_units,
          COALESCE((
            SELECT SUM(s.units_sold + s.units_lost + s.units_returned)
            FROM settlements s
            WHERE s.delivery_id = d.id
          ), 0) AS accounted
        FROM deliveries d
        INNER JOIN batches b ON b.id = d.batch_id
        LEFT JOIN quality_checks qc ON qc.batch_id = b.id
        WHERE d.selling_point_id = ?
        ORDER BY d.delivered_at ASC
        ''',
        [point.id],
      );

      final availByProd = <String, int>{};
      final costSumByProd = <String, int>{};
      final oldestBatchByProd = <String, int>{};
      final oldestAgeByProd = <String, int>{};

      for (final d in delivRows) {
        final delivered = (d['units_delivered']! as num).toInt();
        final accounted = (d['accounted']! as num).toInt();
        final rem = delivered - accounted;
        if (rem <= 0) continue;

        final pid = d['product_id']! as String;
        final totalCost = (d['total_cost_cup']! as num).toInt();
        final good =
            (d['good_units'] as num?)?.toInt() ??
            (d['expected_units']! as num).toInt();
        final unitCost = good > 0 ? (totalCost / good).round() : 0;
        final ageDays = now
            .difference(
              DateTime.fromMillisecondsSinceEpoch(
                (d['delivered_at']! as num).toInt(),
              ),
            )
            .inDays;

        availByProd[pid] = (availByProd[pid] ?? 0) + rem;
        costSumByProd[pid] = (costSumByProd[pid] ?? 0) + (rem * unitCost);
        oldestBatchByProd.putIfAbsent(
          pid,
          () => (d['batch_number']! as num).toInt(),
        );
        oldestAgeByProd.putIfAbsent(pid, () => ageDays);
      }

      final perPlace = <LossProductStockDto>[];
      for (final p in prodRows) {
        final pid = p['id']! as String;
        final avail = availByProd[pid] ?? 0;
        final costSum = costSumByProd[pid] ?? 0;
        perPlace.add(
          LossProductStockDto(
            productId: pid,
            productName: p['name']! as String,
            availableUnits: avail,
            unitCostCup: avail > 0 ? (costSum / avail).round() : 0,
            oldestBatchNumber: oldestBatchByProd[pid],
            oldestAgeDays: oldestAgeByProd[pid],
            shelfLifeDays: (p['shelf_life_days']! as num).toInt(),
          ),
        );
      }
      placeProductsByPointId[point.id] = perPlace;
    }

    return LossContextDto(
      homeProducts: homeProducts,
      places: places,
      placeProductsByPointId: placeProductsByPointId,
    );
  }

  @override
  Future<RecordedLossDto> insertLoss(LossDraftDto draft) async {
    if (draft.units <= 0) {
      throw ArgumentError('Debes anotar al menos 1 unidad perdida.');
    }
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    return _database.transaction((txn) async {
      final prodRows = await txn.query(
        'products',
        columns: ['name'],
        where: 'id = ?',
        whereArgs: [draft.productId],
        limit: 1,
      );
      if (prodRows.isEmpty) {
        throw StateError('Producto no encontrado: ${draft.productId}');
      }
      final productName = prodRows.first['name']! as String;

      final lossIds = <String>[];
      final settlementIds = <String>[];
      var totalLost = 0;
      var totalLossCost = 0;

      if (draft.sellingPointId == null) {
        // Pérdida en casa: descontar FIFO de tandas con stock disponible.
        final batches = await _loadCompletedBatchesForProduct(
          txn,
          draft.productId,
        );
        if (batches.isEmpty) {
          throw StateError('No hay tandas completadas para $productName.');
        }

        var remaining = draft.units;
        var seq = 0;
        for (final batch in batches) {
          if (remaining <= 0) break;
          if (batch.availableAtHome <= 0) continue;
          final take = remaining < batch.availableAtHome
              ? remaining
              : batch.availableAtHome;
          final lossId = 'loss_home_${draft.productId}_${nowMs}_$seq';
          seq++;
          lossIds.add(lossId);
          await txn.insert('losses', {
            'id': lossId,
            'batch_id': batch.batchId,
            'product_id': draft.productId,
            'selling_point_id': null,
            'units_lost': take,
            'reason': draft.reasonRaw,
            'recorded_at': nowMs,
          });
          totalLost += take;
          totalLossCost += BatchCostMath.proportionalCostCup(
            units: take,
            totalCostCup: batch.totalCostCup,
            goodUnits: batch.goodUnits,
          );
          remaining -= take;
        }

        if (remaining > 0) {
          final fallback = batches.last;
          final lossId = 'loss_home_${draft.productId}_${nowMs}_extra';
          lossIds.add(lossId);
          await txn.insert('losses', {
            'id': lossId,
            'batch_id': fallback.batchId,
            'product_id': draft.productId,
            'selling_point_id': null,
            'units_lost': remaining,
            'reason': draft.reasonRaw,
            'recorded_at': nowMs,
          });
          totalLost += remaining;
          totalLossCost += BatchCostMath.proportionalCostCup(
            units: remaining,
            totalCostCup: fallback.totalCostCup,
            goodUnits: fallback.goodUnits,
          );
        }
      } else {
        // Pérdida en lugar: registrar en settlements.units_lost y espejo en losses.
        final delivRows = await txn.rawQuery(
          '''
          SELECT
            d.id,
            d.batch_id,
            d.units_delivered,
            b.total_cost_cup,
            b.expected_units,
            qc.good_units,
            COALESCE((
              SELECT SUM(s.units_sold + s.units_lost + s.units_returned)
              FROM settlements s
              WHERE s.delivery_id = d.id
            ), 0) AS accounted
          FROM deliveries d
          INNER JOIN batches b ON b.id = d.batch_id
          LEFT JOIN quality_checks qc ON qc.batch_id = b.id
          WHERE d.selling_point_id = ? AND d.product_id = ?
          ORDER BY d.delivered_at ASC
          ''',
          [draft.sellingPointId, draft.productId],
        );

        var remaining = draft.units;
        var seq = 0;
        for (final r in delivRows) {
          if (remaining <= 0) break;
          final delivered = (r['units_delivered']! as num).toInt();
          final accounted = (r['accounted']! as num).toInt();
          final avail = delivered - accounted;
          if (avail <= 0) continue;

          final take = remaining < avail ? remaining : avail;
          final totalCost = (r['total_cost_cup']! as num).toInt();
          final good =
              (r['good_units'] as num?)?.toInt() ??
              (r['expected_units']! as num).toInt();
          final takeCost = BatchCostMath.proportionalCostCup(
            units: take,
            totalCostCup: totalCost,
            goodUnits: good,
          );

          final setId = 'set_loss_${draft.sellingPointId}_${nowMs}_$seq';
          final lossId = 'loss_sp_${draft.sellingPointId}_${nowMs}_$seq';
          seq++;
          settlementIds.add(setId);
          lossIds.add(lossId);

          await txn.insert('settlements', {
            'id': setId,
            'selling_point_id': draft.sellingPointId,
            'delivery_id': r['id']! as String,
            'units_sold': 0,
            'units_lost': take,
            'units_returned': 0,
            'expected_amount_cup': 0,
            'received_amount_cup': 0,
            'settled_at': nowMs,
          });
          await txn.insert('losses', {
            'id': lossId,
            'batch_id': r['batch_id']! as String,
            'product_id': draft.productId,
            'selling_point_id': draft.sellingPointId,
            'units_lost': take,
            'reason': draft.reasonRaw,
            'recorded_at': nowMs,
          });
          totalLost += take;
          totalLossCost += takeCost;
          remaining -= take;
        }
      }

      return RecordedLossDto(
        lossIds: lossIds,
        settlementIds: settlementIds,
        unitsLost: totalLost,
        lossCostCup: totalLossCost,
        productName: productName,
      );
    });
  }

  @override
  Future<void> undoLoss(RecordedLossDto loss) async {
    await _database.transaction((txn) async {
      for (final id in loss.lossIds) {
        await txn.delete('losses', where: 'id = ?', whereArgs: [id]);
      }
      for (final id in loss.settlementIds) {
        await txn.delete('settlements', where: 'id = ?', whereArgs: [id]);
      }
    });
  }
}

class _SaleFeedGroup {
  _SaleFeedGroup({
    required this.groupId,
    required this.paymentMethod,
    required this.timestampMs,
  });

  final String groupId;
  final PaymentMethod paymentMethod;
  int timestampMs;
  int totalUnits = 0;
  int totalAmountCup = 0;
  final Set<String> productNames = {};
}

class _SaleDetailLineAccumulator {
  _SaleDetailLineAccumulator({
    required this.productId,
    required this.productName,
  });

  final String productId;
  final String productName;
  int units = 0;
  int totalAmountCup = 0;
  int totalCostCup = 0;
  final List<SaleBatchSliceDto> slices = [];
}

class _PlaceUnitAccumulator {
  _PlaceUnitAccumulator({
    required this.productId,
    required this.productName,
    required this.shelfLifeDays,
    required this.unitPriceCup,
    required this.oldestAgeDays,
  });

  final String productId;
  final String productName;
  final int shelfLifeDays;
  int unitsThere = 0;
  int totalCostCup = 0;
  int unitPriceCup;
  int oldestAgeDays;
}

class _OpenReturnSlice {
  const _OpenReturnSlice({
    required this.deliveryId,
    required this.batchId,
    required this.remaining,
    required this.unitCostCup,
    required this.batchTotalCostCup,
    required this.batchGoodUnits,
  });

  final String deliveryId;
  final String batchId;
  final int remaining;
  final int unitCostCup;
  final int batchTotalCostCup;
  final int batchGoodUnits;
}

class _OpenGroupAccumulator {
  _OpenGroupAccumulator({
    required this.productId,
    required this.productName,
    required this.unitPriceCup,
    required this.oldestAgeDays,
  });

  final String productId;
  final String productName;
  int unitsThere = 0;
  int unitPriceCup;
  int oldestAgeDays;
}

class _OpenDeliverySlice {
  const _OpenDeliverySlice({
    required this.deliveryId,
    required this.remaining,
    required this.unitPriceCup,
  });

  final String deliveryId;
  final int remaining;
  final int unitPriceCup;
}

class _PendingSettlementInsert {
  const _PendingSettlementInsert({
    required this.deliveryId,
    required this.unitsSold,
    required this.unitsLost,
    required this.expectedCup,
  });

  final String deliveryId;
  final int unitsSold;
  final int unitsLost;
  final int expectedCup;
}
