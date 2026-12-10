import 'package:recetas/core/core.dart';
import 'package:recetas/data/datasource/batch/datasources.dart';
import 'package:recetas/data/datasource/dashboard/dashboard_datasource.dart';
import 'package:recetas/data/datasource/local/datasources.dart';
import 'package:recetas/data/model/dashboard/models.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/model/dashboard/models.dart';

/// Implementación SQLite de [DashboardDt] que consolida métricas reales.
class DashboardImplDt implements DashboardDt {
  DashboardImplDt(this._database, this._batchDatasource);

  final LocalDatabaseDt _database;
  final BatchDt _batchDatasource;

  @override
  Future<DashboardSnapshotDto> fetchSnapshot(DashboardPeriod period) async {
    final db = _database.db;
    final now = DateTime.now();
    final days = period == DashboardPeriod.week ? 7 : 30;
    final sinceMs = now.subtract(Duration(days: days)).millisecondsSinceEpoch;

    final batchCountRow = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM batches',
    );
    final hasAnyBatches = (batchCountRow.first['cnt']! as num).toInt() > 0;

    final supCountRow = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM supplies',
    );
    final hasSupplies = (supCountRow.first['cnt']! as num).toInt() > 0;

    final prodCountRow = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM products',
    );
    final hasProducts = (prodCountRow.first['cnt']! as num).toInt() > 0;

    final rateRow = await db.query(
      'exchange_rates',
      columns: ['rate_cup_per_usd'],
      orderBy: 'recorded_at DESC',
      limit: 1,
    );
    final usdRate = rateRow.isNotEmpty
        ? (rateRow.first['rate_cup_per_usd']! as num).toInt()
        : 980;

    final activeOven = await _batchDatasource.fetchActiveOvenBatch();

    if (!hasAnyBatches) {
      return DashboardSnapshotDto(
        period: period,
        hasAnyBatches: false,
        hasSupplies: hasSupplies,
        hasProducts: hasProducts,
        realProfitCup: 0,
        pocketCup: 0,
        pocketTone: PocketTone.healthy,
        unitsOnStreet: 0,
        amountOwedCup: 0,
        batchesInPeriod: 0,
        unitsSoldInPeriod: 0,
        usdRate: usdRate,
        activeOvenBatch: activeOven,
      );
    }

    // Costo total y unidades buenas por tanda para calcular costos proporcionales exactos.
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

    final batchesInPeriodRow = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM batches WHERE started_at >= ?',
      [sinceMs],
    );
    final batchesInPeriod = (batchesInPeriodRow.first['cnt']! as num).toInt();

    // Ventas directas en el período
    final salesRows = await db.query(
      'sales',
      where: 'sold_at >= ?',
      whereArgs: [sinceMs],
    );
    var directRevenue = 0;
    var directSoldUnits = 0;
    var directSoldCost = 0;
    for (final s in salesRows) {
      final units = (s['units_sold']! as num).toInt();
      final amount = (s['total_amount_cup']! as num).toInt();
      directRevenue += amount;
      directSoldUnits += units;
      directSoldCost += costForBatch(s['batch_id']! as String, units);
    }

    // Cuadres en lugares dentro del período
    final settlementRows = await db.rawQuery(
      '''
      SELECT
        s.units_sold,
        s.units_lost,
        s.expected_amount_cup,
        s.received_amount_cup,
        d.batch_id
      FROM settlements s
      LEFT JOIN deliveries d ON d.id = s.delivery_id
      WHERE s.settled_at >= ?
      ''',
      [sinceMs],
    );
    var settledExpected = 0;
    var settledReceived = 0;
    var settledSoldUnits = 0;
    var settledCost = 0;
    for (final st in settlementRows) {
      final unitsSold = (st['units_sold']! as num).toInt();
      final unitsLost = (st['units_lost']! as num).toInt();
      final expected = (st['expected_amount_cup']! as num).toInt();
      final received = (st['received_amount_cup']! as num).toInt();
      final batchId = st['batch_id'] as String?;
      settledExpected += expected;
      settledReceived += received;
      settledSoldUnits += unitsSold;
      settledCost += costForBatch(batchId, unitsSold + unitsLost);
    }

    // Pérdidas directas en casa (las de lugares ya cuentan en settlements.units_lost)
    final lossRows = await db.query(
      'losses',
      where: 'recorded_at >= ? AND selling_point_id IS NULL',
      whereArgs: [sinceMs],
    );
    var lossesCost = 0;
    for (final l in lossRows) {
      final units = (l['units_lost']! as num).toInt();
      lossesCost += costForBatch(l['batch_id']! as String, units);
    }

    // Pérdidas por deterioro o derrame registradas al contar almacén
    final countLossAgg = await db.rawQuery(
      "SELECT COALESCE(SUM(cost_impact_cup), 0) AS total FROM supply_movements WHERE kind = 'count_loss' AND created_at >= ?",
      [sinceMs],
    );
    final warehouseLossCost = (countLossAgg.first['total']! as num).toInt();

    // Compras de insumos en el período
    final purchaseAgg = await db.rawQuery(
      'SELECT COALESCE(SUM(total_paid_cup), 0) AS total FROM supply_purchases WHERE purchased_at >= ?',
      [sinceMs],
    );
    final purchasesInPeriod = (purchaseAgg.first['total']! as num).toInt();

    final realProfitCup =
        (directRevenue + settledExpected) -
        directSoldCost -
        settledCost -
        lossesCost -
        warehouseLossCost;
    final pocketCup = (directRevenue + settledReceived) - purchasesInPeriod;

    final PocketTone pocketTone;
    if (realProfitCup >= 0 && pocketCup < 0) {
      pocketTone = PocketTone.stockInvestment;
    } else if (realProfitCup < 0) {
      pocketTone = PocketTone.marginLoss;
    } else {
      pocketTone = PocketTone.healthy;
    }

    // Unidades actuales en la calle y saldo total por cobrar
    final deliveredAgg = await db.rawQuery(
      'SELECT COALESCE(SUM(units_delivered), 0) AS total FROM deliveries',
    );
    final settledAllAgg = await db.rawQuery('''
      SELECT
        COALESCE(SUM(units_sold + units_lost + units_returned), 0) AS accounted,
        COALESCE(SUM(expected_amount_cup - received_amount_cup), 0) AS owed
      FROM settlements
    ''');
    final totalDelivered = (deliveredAgg.first['total']! as num).toInt();
    final totalAccounted = (settledAllAgg.first['accounted']! as num).toInt();
    final unitsOnStreet = totalDelivered - totalAccounted < 0
        ? 0
        : totalDelivered - totalAccounted;
    final rawOwed = (settledAllAgg.first['owed']! as num).toInt();
    final amountOwedCup = rawOwed < 0 ? 0 : rawOwed;

    final alerts = await _buildAlerts(now: now);

    return DashboardSnapshotDto(
      period: period,
      hasAnyBatches: true,
      hasSupplies: hasSupplies,
      hasProducts: hasProducts,
      realProfitCup: realProfitCup,
      pocketCup: pocketCup,
      pocketTone: pocketTone,
      unitsOnStreet: unitsOnStreet,
      amountOwedCup: amountOwedCup,
      batchesInPeriod: batchesInPeriod,
      unitsSoldInPeriod: directSoldUnits + settledSoldUnits,
      usdRate: usdRate,
      activeOvenBatch: activeOven,
      alerts: alerts,
    );
  }

  Future<List<DashboardAlertDto>> _buildAlerts({required DateTime now}) async {
    final db = _database.db;
    final dismissedRows = await db.query(
      'dismissed_alerts',
      columns: ['alert_key'],
    );
    final dismissed = dismissedRows
        .map((e) => e['alert_key']! as String)
        .toSet();

    final alerts = <DashboardAlertDto>[];

    // 1) Tandas pendientes de control de calidad
    final pendingRows = await db.rawQuery('''
      SELECT b.id, b.batch_number, b.expected_units, p.name AS product_name
      FROM batches b
      INNER JOIN products p ON p.id = b.product_id
      WHERE b.status = 'pending_qc'
      ORDER BY b.finished_baking_at DESC
    ''');
    for (final row in pendingRows) {
      final id = row['id']! as String;
      final key = 'pending_qc_$id';
      if (dismissed.contains(key)) continue;
      final batchNumber = (row['batch_number']! as num).toInt();
      final expected = (row['expected_units']! as num).toInt();
      final productName = row['product_name']! as String;
      alerts.add(
        DashboardAlertDto(
          key: key,
          kind: DashboardAlertKind.pendingQc,
          group: DashboardAlertGroup.today,
          actionKind: DashboardAlertAction.reviewBatch,
          lead: 'Tanda $batchNumber de $productName:',
          body: ' falta contar cuántas salieron.',
          why: 'Esperabas $expected unidades y el horneado ya terminó.',
          targetBatchId: id,
        ),
      );
    }

    // 2) Avisos de frescura en lugares
    final deliveryRows = await db.rawQuery('''
      SELECT
        d.id,
        d.selling_point_id,
        d.units_delivered,
        d.delivered_at,
        p.name AS product_name,
        p.shelf_life_days,
        p.default_price_cup,
        sp.name AS point_name,
        COALESCE((
          SELECT SUM(s.units_sold + s.units_lost + s.units_returned)
          FROM settlements s
          WHERE s.delivery_id = d.id
        ), 0) AS accounted
      FROM deliveries d
      INNER JOIN products p ON p.id = d.product_id
      INNER JOIN selling_points sp ON sp.id = d.selling_point_id
      ORDER BY d.delivered_at ASC
    ''');
    for (final row in deliveryRows) {
      final delivered = (row['units_delivered']! as num).toInt();
      final accounted = (row['accounted']! as num).toInt();
      final remaining = delivered - accounted;
      if (remaining <= 0) continue;

      final deliveredAt = DateTime.fromMillisecondsSinceEpoch(
        (row['delivered_at']! as num).toInt(),
      );
      final ageDays = now.difference(deliveredAt).inDays;
      final shelfLife = (row['shelf_life_days']! as num).toInt();
      if (ageDays < shelfLife - 1) continue;

      final key = 'freshness_${row['id']! as String}';
      if (dismissed.contains(key)) continue;
      final productName = (row['product_name']! as String).toLowerCase();
      final pointName = row['point_name']! as String;
      final defaultPrice = (row['default_price_cup']! as num).toInt();
      final riskValue = MoneyFormat.cup(remaining * defaultPrice);
      alerts.add(
        DashboardAlertDto(
          key: key,
          kind: DashboardAlertKind.freshness,
          group: DashboardAlertGroup.today,
          actionKind: DashboardAlertAction.settlePlace,
          lead: '$remaining $productName',
          body: ' en $pointName tienen $ageDays días',
          why:
              'Duran $shelfLife días. Si no se mueven pronto arriesgas $riskValue.',
          targetSellingPointId: row['selling_point_id']! as String,
        ),
      );
    }

    // 3) Recordatorios de cobro por lugar
    final owedRows = await db.rawQuery('''
      SELECT
        sp.id,
        sp.name AS point_name,
        COALESCE(SUM(s.expected_amount_cup - s.received_amount_cup), 0) AS owed
      FROM settlements s
      INNER JOIN selling_points sp ON sp.id = s.selling_point_id
      GROUP BY sp.id, sp.name
      HAVING owed > 0
      ORDER BY owed DESC
    ''');
    for (final row in owedRows) {
      final id = row['id']! as String;
      final key = 'collection_$id';
      if (dismissed.contains(key)) continue;
      final owed = (row['owed']! as num).toInt();
      final pointName = row['point_name']! as String;
      alerts.add(
        DashboardAlertDto(
          key: key,
          kind: DashboardAlertKind.collection,
          group: DashboardAlertGroup.today,
          actionKind: DashboardAlertAction.settlePlace,
          lead: pointName,
          body: ' te debe ${MoneyFormat.cup(owed)}',
          why: 'Saldo pendiente de entregas cerradas en este lugar.',
          targetSellingPointId: id,
        ),
      );
    }

    // 4) Consejos basados en margen actual por receta
    final prodVerRows = await db.rawQuery('''
      SELECT
        p.id AS product_id,
        p.name AS product_name,
        p.default_price_cup,
        rv.id AS version_id,
        rv.expected_yield
      FROM products p
      INNER JOIN recipe_versions rv ON rv.product_id = p.id
      WHERE rv.is_best = 1
      ORDER BY p.sort_order ASC
    ''');
    for (final row in prodVerRows) {
      final productId = row['product_id']! as String;
      final key = 'tip_margin_$productId';
      if (dismissed.contains(key)) continue;
      final yieldCount = (row['expected_yield']! as num).toInt();
      if (yieldCount <= 0) continue;

      final versionId = row['version_id']! as String;
      final ingRows = await db.rawQuery(
        '''
        SELECT
          ri.supply_id,
          ri.quantity,
          ri.unit,
          s.buy_unit,
          s.last_price_cup
        FROM recipe_ingredients ri
        INNER JOIN supplies s ON s.id = ri.supply_id
        WHERE ri.version_id = ?
        ''',
        [versionId],
      );
      final convBySupply = <String, Map<String, double>>{};
      final supIds = ingRows
          .map((r) => r['supply_id']! as String)
          .toSet()
          .toList();
      if (supIds.isNotEmpty) {
        final ph = List.filled(supIds.length, '?').join(',');
        final convRows = await db.rawQuery(
          'SELECT supply_id, recipe_unit, units_per_buy_unit FROM supply_conversions WHERE supply_id IN ($ph)',
          supIds,
        );
        for (final c in convRows) {
          final sid = c['supply_id']! as String;
          convBySupply.putIfAbsent(sid, () => {})[c['recipe_unit']! as String] =
              (c['units_per_buy_unit']! as num).toDouble();
        }
      }
      var ingCost = 0;
      for (final ing in ingRows) {
        final sid = ing['supply_id']! as String;
        ingCost += SupplyCostMath.lineCostCup(
          quantity: (ing['quantity']! as num).toDouble(),
          recipeUnit: ing['unit']! as String,
          buyUnit: ing['buy_unit']! as String,
          buyUnitPriceCup: (ing['last_price_cup']! as num).toInt(),
          customConversions: convBySupply[sid],
        );
      }
      final extrasRow = await db.query(
        'batches',
        columns: ['extras_cost_cup'],
        where: 'version_id = ?',
        whereArgs: [versionId],
        orderBy: 'started_at DESC',
        limit: 1,
      );
      final extras = extrasRow.isNotEmpty
          ? (extrasRow.first['extras_cost_cup']! as num).toInt()
          : 210;
      final unitCost = BatchCostMath.unitCostCup(
        totalCostCup: ingCost + extras,
        goodUnits: yieldCount,
      );
      final price = (row['default_price_cup']! as num).toInt();
      if (price <= 0) continue;

      final marginPct = (price - unitCost) / price;
      if (marginPct < 0.15) {
        final suggested = PriceMath.roundToFiveCeil((unitCost * 1.4).round());
        final prodName = row['product_name']! as String;
        alerts.add(
          DashboardAlertDto(
            key: key,
            kind: DashboardAlertKind.priceTip,
            group: DashboardAlertGroup.tips,
            actionKind: DashboardAlertAction.openCalculator,
            lead:
                'Sube ${prodName.toLowerCase()} a ${MoneyFormat.groupInt(suggested)} CUP.',
            body: ' Hoy cada uno cuesta ${MoneyFormat.groupInt(unitCost)}.',
            why:
                'Lo vendes a ${MoneyFormat.groupInt(price)} CUP y apenas deja ${MoneyFormat.signedNumber(price - unitCost)} c/u.',
            targetProductId: productId,
          ),
        );
      }
    }

    // 5) Subidas recientes de precio en insumos (>= 8 %)
    final supplyRows = await db.query(
      'supplies',
      orderBy: 'last_purchased_at DESC',
    );
    for (final s in supplyRows) {
      final prev = (s['previous_price_cup'] as num?)?.toInt();
      final last = (s['last_price_cup']! as num).toInt();
      if (prev == null || prev <= 0 || last <= prev) continue;
      final pct = (((last - prev) / prev) * 100).round();
      if (pct < 8) continue;

      final id = s['id']! as String;
      final key = 'price_up_${id}_$last';
      if (dismissed.contains(key)) continue;
      final name = s['name']! as String;
      final unit = s['buy_unit']! as String;
      alerts.add(
        DashboardAlertDto(
          key: key,
          kind: DashboardAlertKind.priceTip,
          group: DashboardAlertGroup.prices,
          actionKind: DashboardAlertAction.openPurchase,
          lead: '$name subió $pct%',
          body:
              ' (de ${MoneyFormat.groupInt(prev)} a ${MoneyFormat.groupInt(last)}/$unit).',
          why: 'Conviene revisar tus recetas que usan ${name.toLowerCase()}.',
          targetSupplyId: id,
        ),
      );
    }

    // 6) Alerta agrupada N4 de almacén (insumos por debajo o en su mínimo)
    final lowRows = await db.rawQuery('''
      SELECT id, name
      FROM supplies
      WHERE min_stock > 0 AND stock_quantity <= min_stock
      ORDER BY (stock_quantity / min_stock) ASC, name ASC
    ''');
    if (lowRows.isNotEmpty) {
      final lowIds = lowRows.map((r) => r['id']! as String).join('_');
      final key = 'low_stock_${lowIds.hashCode}';
      if (!dismissed.contains(key)) {
        final names = lowRows
            .map((r) => (r['name']! as String).toLowerCase())
            .toList();
        final String joinedNames;
        if (names.length == 1) {
          joinedNames = names.first;
        } else if (names.length == 2) {
          joinedNames = '${names[0]} y ${names[1]}';
        } else {
          joinedNames = '${names.take(2).join(', ')} y ${names.length - 2} más';
        }
        alerts.add(
          DashboardAlertDto(
            key: key,
            kind: DashboardAlertKind.lowStock,
            group: DashboardAlertGroup.shopping,
            actionKind: DashboardAlertAction.openShoppingList,
            lead: 'Queda poca $joinedNames',
            body: ' · ${lowRows.length} en la lista para comprar.',
            why: 'Tu almacén bajó del mínimo que configuraste.',
          ),
        );
      }
    }

    return alerts;
  }

  @override
  Future<void> insertDismissedAlert(String alertKey) async {
    await _database.db.rawInsert(
      'INSERT OR REPLACE INTO dismissed_alerts (alert_key, dismissed_at) VALUES (?, ?)',
      [alertKey, DateTime.now().millisecondsSinceEpoch],
    );
  }

  @override
  Future<ReportsSnapshotDto> fetchReports(ReportPeriod period) async {
    final db = _database.db;
    final now = DateTime.now();
    final int fromMs;
    final int toMs;

    switch (period) {
      case ReportPeriod.week:
        fromMs = now.subtract(const Duration(days: 7)).millisecondsSinceEpoch;
        toMs = now.millisecondsSinceEpoch + 1;
      case ReportPeriod.month:
        fromMs = now.subtract(const Duration(days: 30)).millisecondsSinceEpoch;
        toMs = now.millisecondsSinceEpoch + 1;
      case ReportPeriod.previousMonth:
        fromMs = now.subtract(const Duration(days: 60)).millisecondsSinceEpoch;
        toMs = now.subtract(const Duration(days: 30)).millisecondsSinceEpoch;
    }

    // Costos totales y buenas reales por tanda para cálculos proporcionales exactos
    final batchCostSpec = <String, ({int totalCost, int goodUnits})>{};
    final batchProduct = <String, String>{};
    final productNames = <String, String>{};
    final batchRows = await db.rawQuery('''
      SELECT
        b.id,
        b.product_id,
        b.batch_number,
        b.total_cost_cup,
        b.expected_units,
        b.started_at,
        p.name AS product_name,
        rv.code AS version_code,
        qc.good_units
      FROM batches b
      INNER JOIN products p ON p.id = b.product_id
      INNER JOIN recipe_versions rv ON rv.id = b.version_id
      LEFT JOIN quality_checks qc ON qc.batch_id = b.id
      ORDER BY b.started_at DESC
    ''');
    for (final row in batchRows) {
      final bid = row['id']! as String;
      final pid = row['product_id']! as String;
      final total = (row['total_cost_cup']! as num).toInt();
      final good =
          (row['good_units'] as num?)?.toInt() ??
          (row['expected_units']! as num).toInt();
      batchCostSpec[bid] = (totalCost: total, goodUnits: good);
      batchProduct[bid] = pid;
      productNames[pid] = row['product_name']! as String;
    }

    int costForBatch(String? bid, int units) {
      if (bid == null || units <= 0) return 0;
      final spec = batchCostSpec[bid];
      if (spec == null) return 0;
      return BatchCostMath.proportionalCostCup(
        units: units,
        totalCostCup: spec.totalCost,
        goodUnits: spec.goodUnits,
      );
    }

    final salesRows = await db.query(
      'sales',
      where: 'sold_at >= ? AND sold_at < ?',
      whereArgs: [fromMs, toMs],
    );
    final settleRows = await db.rawQuery(
      '''
      SELECT
        s.*,
        sp.name AS point_name,
        d.batch_id,
        d.product_id
      FROM settlements s
      INNER JOIN selling_points sp ON sp.id = s.selling_point_id
      LEFT JOIN deliveries d ON d.id = s.delivery_id
      WHERE s.settled_at >= ? AND s.settled_at < ?
      ''',
      [fromMs, toMs],
    );
    final lossRows = await db.query(
      'losses',
      where:
          'recorded_at >= ? AND recorded_at < ? AND selling_point_id IS NULL',
      whereArgs: [fromMs, toMs],
    );
    final countLossAgg = await db.rawQuery(
      "SELECT COALESCE(SUM(cost_impact_cup), 0) AS total FROM supply_movements WHERE kind = 'count_loss' AND created_at >= ? AND created_at < ?",
      [fromMs, toMs],
    );
    final warehouseLossCost = (countLossAgg.first['total']! as num).toInt();
    final purchaseAgg = await db.rawQuery(
      'SELECT COALESCE(SUM(total_paid_cup), 0) AS total FROM supply_purchases WHERE purchased_at >= ? AND purchased_at < ?',
      [fromMs, toMs],
    );
    final purchasesCup = (purchaseAgg.first['total']! as num).toInt();

    var totalExpectedRev = 0;
    var totalCashIn = 0;
    var totalCostOfSoldAndLost = 0;

    final prodSoldUnits = <String, int>{};
    final prodProfit = <String, int>{};
    final batchSoldProfit = <String, int>{};
    final placeSoldUnits = <String, int>{};
    final placeProfit = <String, int>{};
    final placeNames = <String, String>{};

    for (final s in salesRows) {
      final pid = s['product_id']! as String;
      final bid = s['batch_id']! as String;
      final units = (s['units_sold']! as num).toInt();
      final amount = (s['total_amount_cup']! as num).toInt();
      final cost = costForBatch(bid, units);
      final profit = amount - cost;

      totalExpectedRev += amount;
      totalCashIn += amount;
      totalCostOfSoldAndLost += cost;

      prodSoldUnits[pid] = (prodSoldUnits[pid] ?? 0) + units;
      prodProfit[pid] = (prodProfit[pid] ?? 0) + profit;
      batchSoldProfit[bid] = (batchSoldProfit[bid] ?? 0) + profit;

      placeNames['_home'] = 'En casa';
      placeSoldUnits['_home'] = (placeSoldUnits['_home'] ?? 0) + units;
      placeProfit['_home'] = (placeProfit['_home'] ?? 0) + profit;
    }

    var totalLossUnits = 0;
    var totalLossCost = 0;

    for (final st in settleRows) {
      final spId = st['selling_point_id']! as String;
      final pointName = st['point_name']! as String;
      final unitsSold = (st['units_sold']! as num).toInt();
      final unitsLost = (st['units_lost']! as num).toInt();
      final expected = (st['expected_amount_cup']! as num).toInt();
      final received = (st['received_amount_cup']! as num).toInt();
      final bid = st['batch_id'] as String?;
      final pid =
          st['product_id'] as String? ??
          (bid != null ? batchProduct[bid] : null);
      final soldCost = costForBatch(bid, unitsSold);
      final settledUnitsCost = costForBatch(bid, unitsSold + unitsLost);
      // Ajustar lostCost para mantener exactamente soldCost + lostCost == settledUnitsCost.
      final adjLostCost = settledUnitsCost - soldCost;
      final grossProfit = expected - soldCost;
      final placeNetProfit = expected - settledUnitsCost;

      totalExpectedRev += expected;
      totalCashIn += received;
      totalCostOfSoldAndLost += settledUnitsCost;

      if (unitsLost > 0) {
        totalLossUnits += unitsLost;
        totalLossCost += adjLostCost;
      }

      if (pid != null) {
        prodSoldUnits[pid] = (prodSoldUnits[pid] ?? 0) + unitsSold;
        prodProfit[pid] = (prodProfit[pid] ?? 0) + grossProfit;
      }
      if (bid != null) {
        batchSoldProfit[bid] = (batchSoldProfit[bid] ?? 0) + placeNetProfit;
      }

      placeNames[spId] = pointName;
      placeSoldUnits[spId] = (placeSoldUnits[spId] ?? 0) + unitsSold;
      placeProfit[spId] = (placeProfit[spId] ?? 0) + placeNetProfit;
    }

    for (final l in lossRows) {
      final bid = l['batch_id']! as String;
      final units = (l['units_lost']! as num).toInt();
      final spId = (l['selling_point_id'] as String?) ?? '_home';
      final cost = costForBatch(bid, units);
      totalLossUnits += units;
      totalLossCost += cost;
      totalCostOfSoldAndLost += cost;

      batchSoldProfit[bid] = (batchSoldProfit[bid] ?? 0) - cost;
      if (spId == '_home') {
        placeNames.putIfAbsent('_home', () => 'En casa');
        placeSoldUnits.putIfAbsent('_home', () => 0);
      }
      placeProfit[spId] = (placeProfit[spId] ?? 0) - cost;
    }

    if (warehouseLossCost > 0) {
      totalLossCost += warehouseLossCost;
      totalCostOfSoldAndLost += warehouseLossCost;
      placeNames['_warehouse'] = 'Almacén';
      placeSoldUnits['_warehouse'] = 0;
      placeProfit['_warehouse'] = -warehouseLossCost;
    }

    final realProfitCup = totalExpectedRev - totalCostOfSoldAndLost;
    final pocketCup = totalCashIn - purchasesCup;

    final PocketTone tone;
    if (realProfitCup >= 0 && pocketCup < 0) {
      tone = PocketTone.stockInvestment;
    } else if (realProfitCup < 0) {
      tone = PocketTone.marginLoss;
    } else {
      tone = PocketTone.healthy;
    }

    List<ReportBreakdownRowDto> normalizeRows(List<ReportBreakdownRowDto> raw) {
      if (raw.isEmpty) return const [];
      raw.sort((a, b) => b.profitCup.compareTo(a.profitCup));
      var maxAbs = 1;
      for (final r in raw) {
        if (r.profitCup.abs() > maxAbs) maxAbs = r.profitCup.abs();
      }
      return raw
          .map(
            (r) => ReportBreakdownRowDto(
              title: r.title,
              subtitle: r.subtitle,
              profitCup: r.profitCup,
              ratio: (r.profitCup.abs() / maxAbs).clamp(0.06, 1.0),
              isLossSummary: r.isLossSummary,
            ),
          )
          .toList();
    }

    final rawProd = <ReportBreakdownRowDto>[
      for (final pid in prodProfit.keys)
        ReportBreakdownRowDto(
          title: productNames[pid] ?? pid,
          subtitle: '${prodSoldUnits[pid] ?? 0} vendidos',
          profitCup: prodProfit[pid] ?? 0,
          ratio: 0,
        ),
      if (totalLossCost > 0)
        ReportBreakdownRowDto(
          title: 'Pérdidas',
          subtitle: warehouseLossCost > 0
              ? (totalLossUnits > 0
                    ? '$totalLossUnits unidades · almacén'
                    : 'Merma en almacén')
              : '$totalLossUnits unidades',
          profitCup: -totalLossCost,
          ratio: 0,
          isLossSummary: true,
        ),
    ];

    final rawBatch = <ReportBreakdownRowDto>[];
    for (final row in batchRows) {
      final bid = row['id']! as String;
      final profit = batchSoldProfit[bid];
      if (profit == null) continue;
      final good =
          (row['good_units'] as num?)?.toInt() ??
          (row['expected_units']! as num).toInt();
      rawBatch.add(
        ReportBreakdownRowDto(
          title:
              '${row['product_name']! as String} ${row['version_code']! as String} · T${(row['batch_number']! as num).toInt()}',
          subtitle: '$good buenas',
          profitCup: profit,
          ratio: 0,
        ),
      );
    }

    final rawPlace = <ReportBreakdownRowDto>[
      for (final spId in placeProfit.keys)
        ReportBreakdownRowDto(
          title: placeNames[spId] ?? spId,
          subtitle: '${placeSoldUnits[spId] ?? 0} vendidas',
          profitCup: placeProfit[spId] ?? 0,
          ratio: 0,
        ),
    ];

    return ReportsSnapshotDto(
      period: period,
      realProfitCup: realProfitCup,
      pocketCup: pocketCup,
      pocketTone: tone,
      byProduct: normalizeRows(rawProd),
      byBatch: normalizeRows(rawBatch),
      byPlace: normalizeRows(rawPlace),
    );
  }
}
