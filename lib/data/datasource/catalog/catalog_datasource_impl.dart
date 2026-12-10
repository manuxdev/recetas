import 'package:recetas/data/datasource/catalog/catalog_datasource.dart';
import 'package:recetas/data/datasource/local/datasources.dart';
import 'package:recetas/data/model/catalog/models.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:sqflite/sqflite.dart';

/// Implementación SQLite de [CatalogDt].
class CatalogImplDt implements CatalogDt {
  CatalogImplDt(this._database);

  final LocalDatabaseDt _database;

  @override
  Future<List<ProductWithStockDto>> fetchProductsWithHomeStock() async {
    final db = _database.db;
    final rows = await db.query(
      'products',
      orderBy: 'sort_order ASC, name ASC',
    );

    final result = <ProductWithStockDto>[];
    for (final row in rows) {
      final product = ProductDto.fromMap(row);
      final produced = await db.rawQuery(
        '''
        SELECT COALESCE(SUM(qc.good_units), 0) AS total
        FROM quality_checks qc
        INNER JOIN batches b ON b.id = qc.batch_id
        WHERE b.product_id = ? AND b.status = 'completed'
        ''',
        [product.id],
      );
      final sold = await db.rawQuery(
        'SELECT COALESCE(SUM(units_sold), 0) AS total FROM sales WHERE product_id = ?',
        [product.id],
      );
      final delivered = await db.rawQuery(
        'SELECT COALESCE(SUM(units_delivered), 0) AS total FROM deliveries WHERE product_id = ?',
        [product.id],
      );
      final returned = await db.rawQuery(
        '''
        SELECT COALESCE(SUM(s.units_returned), 0) AS total
        FROM settlements s
        INNER JOIN deliveries d ON d.id = s.delivery_id
        WHERE d.product_id = ?
        ''',
        [product.id],
      );
      final homeLosses = await db.rawQuery(
        'SELECT COALESCE(SUM(units_lost), 0) AS total FROM losses WHERE product_id = ? AND selling_point_id IS NULL',
        [product.id],
      );

      final pTotal = (produced.first['total']! as num).toInt();
      final sTotal = (sold.first['total']! as num).toInt();
      final dTotal = (delivered.first['total']! as num).toInt();
      final rTotal = (returned.first['total']! as num).toInt();
      final lTotal = (homeLosses.first['total']! as num).toInt();

      final rawAvailable = pTotal - sTotal - dTotal + rTotal - lTotal;
      result.add(
        ProductWithStockDto(
          product: product,
          availableAtHome: rawAvailable < 0 ? 0 : rawAvailable,
        ),
      );
    }
    return result;
  }

  @override
  Future<List<RecipeVersionSummaryDto>> fetchVersionsForProduct(
    String productId,
  ) async {
    final db = _database.db;
    final versionRows = await db.query(
      'recipe_versions',
      where: 'product_id = ?',
      whereArgs: [productId],
      orderBy: 'is_best DESC, created_at DESC',
    );

    final summaries = <RecipeVersionSummaryDto>[];
    for (final row in versionRows) {
      summaries.add(await _buildVersionSummary(row));
    }
    return summaries;
  }

  Future<RecipeVersionSummaryDto> _buildVersionSummary(
    Map<String, Object?> row,
  ) async {
    final db = _database.db;
    final versionId = row['id']! as String;
    final productId = row['product_id']! as String;
    final expectedYield = (row['expected_yield']! as num).toInt();

    final stats = await db.rawQuery(
      '''
      SELECT
        COUNT(*) AS batch_count,
        COALESCE(AVG(qc.rating), 0) AS avg_rating
      FROM batches b
      INNER JOIN quality_checks qc ON qc.batch_id = b.id
      WHERE b.version_id = ? AND b.status = 'completed'
      ''',
      [versionId],
    );

    final batchCount = (stats.first['batch_count']! as num).toInt();
    final avgRating = (stats.first['avg_rating']! as num).toDouble();

    final latestCompleted = await db.rawQuery(
      '''
      SELECT b.total_cost_cup, qc.good_units, qc.missed_tags
      FROM batches b
      INNER JOIN quality_checks qc ON qc.batch_id = b.id
      WHERE b.version_id = ? AND b.status = 'completed'
      ORDER BY b.completed_at DESC
      LIMIT 1
      ''',
      [versionId],
    );

    int lastUnitCost;
    String? lastMissed;
    if (latestCompleted.isNotEmpty) {
      final totalCost = (latestCompleted.first['total_cost_cup']! as num)
          .toInt();
      final goodUnits = (latestCompleted.first['good_units']! as num).toInt();
      lastUnitCost = goodUnits > 0 ? (totalCost / goodUnits).round() : 0;
      final missedRaw = (latestCompleted.first['missed_tags'] as String?) ?? '';
      if (missedRaw.trim().isNotEmpty) {
        lastMissed = missedRaw.split('|').first.trim().toLowerCase();
      }
    } else {
      // Estimar costo con precios actuales y conversiones de insumos si nunca se horneó aún.
      final estIngTotal = await _computeVersionIngredientsCost(db, versionId);
      final estExtras = await _fetchEstimatedExtrasCost(versionId, db: db);
      lastUnitCost = BatchCostMath.unitCostCup(
        totalCostCup: estIngTotal + estExtras,
        goodUnits: expectedYield,
      );
    }

    return RecipeVersionSummaryDto(
      id: versionId,
      productId: productId,
      code: row['code']! as String,
      title: row['title']! as String,
      expectedYield: expectedYield,
      isBest: (row['is_best']! as num).toInt() == 1,
      averageRating: avgRating > 0 ? avgRating : 4.0,
      lastUnitCostCup: lastUnitCost,
      batchCount: batchCount,
      lastMissedNote: lastMissed,
    );
  }

  @override
  Future<RecipeVersionDetailDto?> fetchVersionDetail(String versionId) async {
    final db = _database.db;
    final verRows = await db.query(
      'recipe_versions',
      where: 'id = ?',
      whereArgs: [versionId],
      limit: 1,
    );
    if (verRows.isEmpty) return null;

    final verRow = verRows.first;
    final productId = verRow['product_id']! as String;

    final prodRows = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [productId],
      limit: 1,
    );
    if (prodRows.isEmpty) return null;

    final product = ProductDto.fromMap(prodRows.first);
    final summary = await _buildVersionSummary(verRow);

    final ingRows = await db.rawQuery(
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
      ORDER BY ri.sort_order ASC
      ''',
      [versionId],
    );
    final supplyIds = ingRows
        .map((r) => r['supply_id']! as String)
        .toSet()
        .toList();
    final conversionsBySupply = await _loadConversionsBySupply(db, supplyIds);
    final ingredients = ingRows.map((row) {
      final supId = row['supply_id']! as String;
      final buyUnit = row['buy_unit']! as String;
      final recipeUnit = row['unit']! as String;
      final factor = SupplyCostMath.toBuyUnitFactor(
        recipeUnit: recipeUnit,
        buyUnit: buyUnit,
        customConversions: conversionsBySupply[supId],
      );
      return RecipeIngredientDto.fromMap(
        row,
        conversionFactorToBuyUnit: factor,
      );
    }).toList();

    // Calcular siguiente número de tanda del producto.
    final maxBatchRow = await db.rawQuery(
      'SELECT COALESCE(MAX(batch_number), 0) AS max_num FROM batches WHERE product_id = ?',
      [productId],
    );
    final maxNum = (maxBatchRow.first['max_num']! as num).toInt();

    // Heredar etapas de la última tanda de esa versión si existen; si no, de la receta.
    final lastBatchRows = await db.query(
      'batches',
      columns: ['id', 'batch_number'],
      where: 'version_id = ?',
      whereArgs: [versionId],
      orderBy: 'started_at DESC',
      limit: 1,
    );

    List<RecipeStageDto> stages = const [];
    int? previousBatchNumber;
    var inheritedFromBatch = false;

    if (lastBatchRows.isNotEmpty) {
      final lastBatchId = lastBatchRows.first['id']! as String;
      previousBatchNumber = (lastBatchRows.first['batch_number']! as num)
          .toInt();
      final batchStageRows = await db.query(
        'batch_stages',
        where: 'batch_id = ?',
        whereArgs: [lastBatchId],
        orderBy: 'stage_index ASC',
      );
      if (batchStageRows.isNotEmpty) {
        stages = batchStageRows.map(RecipeStageDto.fromMap).toList();
        inheritedFromBatch = true;
      }
    }

    if (stages.isEmpty) {
      final recipeStageRows = await db.query(
        'recipe_stages',
        where: 'version_id = ?',
        whereArgs: [versionId],
        orderBy: 'stage_index ASC',
      );
      stages = recipeStageRows.map(RecipeStageDto.fromMap).toList();
    }

    return RecipeVersionDetailDto(
      product: product,
      summary: summary,
      ingredients: ingredients,
      stages: stages,
      nextBatchNumber: maxNum + 1,
      previousBatchNumber: previousBatchNumber,
      inheritedStagesFromPreviousBatch: inheritedFromBatch,
    );
  }

  @override
  Future<List<SupplyDto>> fetchAllSupplies() async {
    final rows = await _database.db.query('supplies', orderBy: 'name ASC');
    return rows.map(SupplyDto.fromMap).toList();
  }

  @override
  Future<ExchangeRateDto?> fetchLatestUsdRate() async {
    final rows = await _database.db.query(
      'exchange_rates',
      orderBy: 'recorded_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return ExchangeRateDto.fromMap(rows.first);
  }

  @override
  Future<RecipeVersionSummaryDto> cloneVersionWithNote({
    required String baseVersionId,
    required String changeNote,
  }) async {
    final db = _database.db;
    final baseRows = await db.query(
      'recipe_versions',
      where: 'id = ?',
      whereArgs: [baseVersionId],
      limit: 1,
    );
    if (baseRows.isEmpty) {
      throw StateError('Versión base no encontrada: $baseVersionId');
    }
    final base = baseRows.first;
    final productId = base['product_id']! as String;
    final expectedYield = (base['expected_yield']! as num).toInt();

    final countRows = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM recipe_versions WHERE product_id = ?',
      [productId],
    );
    final nextVerNum = (countRows.first['cnt']! as num).toInt() + 1;
    final newCode = 'v$nextVerNum';
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final newId = 'ver_${productId}_${nextVerNum}_$nowMs';

    final baseIngs = await db.query(
      'recipe_ingredients',
      where: 'version_id = ?',
      whereArgs: [baseVersionId],
      orderBy: 'sort_order ASC',
    );
    final baseStages = await db.query(
      'recipe_stages',
      where: 'version_id = ?',
      whereArgs: [baseVersionId],
      orderBy: 'stage_index ASC',
    );

    await _database.transaction((txn) async {
      await txn.insert('recipe_versions', {
        'id': newId,
        'product_id': productId,
        'code': newCode,
        'title': changeNote,
        'expected_yield': expectedYield,
        'is_best': 0,
        'created_at': nowMs,
      });

      for (var i = 0; i < baseIngs.length; i++) {
        final ing = baseIngs[i];
        await txn.insert('recipe_ingredients', {
          'id': 'ri_${newId}_$i',
          'version_id': newId,
          'supply_id': ing['supply_id'],
          'quantity': ing['quantity'],
          'unit': ing['unit'],
          'sort_order': ing['sort_order'],
        });
      }

      for (var i = 0; i < baseStages.length; i++) {
        final st = baseStages[i];
        await txn.insert('recipe_stages', {
          'id': 'rs_${newId}_$i',
          'version_id': newId,
          'stage_index': st['stage_index'],
          'name': st['name'],
          'temperature_note': st['temperature_note'],
          'minutes': st['minutes'],
        });
      }
    });

    final createdRows = await db.query(
      'recipe_versions',
      where: 'id = ?',
      whereArgs: [newId],
      limit: 1,
    );
    return _buildVersionSummary(createdRows.first);
  }

  @override
  Future<double?> fetchLastPurchaseQuantity(String supplyId) async {
    final rows = await _database.db.query(
      'supply_purchases',
      columns: ['quantity'],
      where: 'supply_id = ?',
      whereArgs: [supplyId],
      orderBy: 'purchased_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return (rows.first['quantity']! as num).toDouble();
  }

  @override
  Future<SupplyRecipeImpactDto?> fetchRecipeImpactForSupply({
    required String supplyId,
    required int newUnitPriceCup,
  }) async {
    final db = _database.db;
    final verRows = await db.rawQuery(
      '''
      SELECT
        rv.id AS version_id,
        rv.code AS version_code,
        rv.expected_yield,
        p.id AS product_id,
        p.name AS product_name
      FROM recipe_ingredients ri
      INNER JOIN recipe_versions rv ON rv.id = ri.version_id
      INNER JOIN products p ON p.id = rv.product_id
      WHERE ri.supply_id = ?
      ORDER BY rv.is_best DESC, rv.created_at DESC
      LIMIT 1
      ''',
      [supplyId],
    );
    if (verRows.isEmpty) return null;
    final target = verRows.first;
    final versionId = target['version_id']! as String;
    final expectedYield = (target['expected_yield']! as num).toInt();
    if (expectedYield <= 0) return null;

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

    final supplyIds = ingRows
        .map((r) => r['supply_id']! as String)
        .toSet()
        .toList();
    final conversionsBySupply = await _loadConversionsBySupply(db, supplyIds);

    var currentIngCost = 0;
    var projectedIngCost = 0;
    for (final row in ingRows) {
      final qty = (row['quantity']! as num).toDouble();
      final recipeUnit = row['unit']! as String;
      final buyUnit = row['buy_unit']! as String;
      final rowSupplyId = row['supply_id']! as String;
      final currentPrice = (row['last_price_cup']! as num).toInt();
      final conv = conversionsBySupply[rowSupplyId];
      currentIngCost += SupplyCostMath.lineCostCup(
        quantity: qty,
        recipeUnit: recipeUnit,
        buyUnit: buyUnit,
        buyUnitPriceCup: currentPrice,
        customConversions: conv,
      );
      projectedIngCost += SupplyCostMath.lineCostCup(
        quantity: qty,
        recipeUnit: recipeUnit,
        buyUnit: buyUnit,
        buyUnitPriceCup: rowSupplyId == supplyId
            ? newUnitPriceCup
            : currentPrice,
        customConversions: conv,
      );
    }

    final extras = await _fetchEstimatedExtrasCost(versionId, db: db);

    return SupplyRecipeImpactDto(
      productId: target['product_id']! as String,
      productName: target['product_name']! as String,
      versionCode: target['version_code']! as String,
      currentUnitCostCup: BatchCostMath.unitCostCup(
        totalCostCup: currentIngCost + extras,
        goodUnits: expectedYield,
      ),
      projectedUnitCostCup: BatchCostMath.unitCostCup(
        totalCostCup: projectedIngCost + extras,
        goodUnits: expectedYield,
      ),
    );
  }

  @override
  Future<SupplyDto> insertSupply({
    required String name,
    required String buyUnit,
    required int initialPriceCup,
  }) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final cleanName = name.trim();
    final id = 'sup_$nowMs';

    await _database.db.insert('supplies', {
      'id': id,
      'name': cleanName,
      'buy_unit': buyUnit.trim(),
      'last_price_cup': initialPriceCup,
      'previous_price_cup': null,
      'last_purchased_at': nowMs,
    });

    final rows = await _database.db.query(
      'supplies',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return SupplyDto.fromMap(rows.first);
  }

  @override
  Future<RecordedSupplyPurchaseDto> insertSupplyPurchase(
    SupplyPurchaseDraftDto draft,
  ) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final purchaseId = 'pur_${draft.supplyId}_$nowMs';

    return _database.transaction((txn) async {
      final supRows = await txn.query(
        'supplies',
        where: 'id = ?',
        whereArgs: [draft.supplyId],
        limit: 1,
      );
      if (supRows.isEmpty) {
        throw StateError('Insumo no encontrado: ${draft.supplyId}');
      }
      final prev = supRows.first;
      final prevLast = (prev['last_price_cup']! as num).toInt();
      final prevPrev = (prev['previous_price_cup'] as num?)?.toInt();
      final prevAtMs = (prev['last_purchased_at'] as num?)?.toInt();
      final prevStock = (prev['stock_quantity'] as num?)?.toDouble() ?? 0.0;
      final buyUnit = prev['buy_unit']! as String;

      final convBySupply = await _loadConversionsBySupply(txn, [
        draft.supplyId,
      ]);
      final addedInBuyUnit = SupplyCostMath.quantityInBuyUnit(
        quantity: draft.quantity,
        recipeUnit: draft.unit,
        buyUnit: buyUnit,
        customConversions: convBySupply[draft.supplyId],
      );
      final newStock = prevStock + addedInBuyUnit;
      final effectiveUnitPrice = addedInBuyUnit > 0
          ? (draft.totalPaidCup / addedInBuyUnit).round()
          : draft.unitPriceCup;

      await txn.insert('supply_purchases', {
        'id': purchaseId,
        'supply_id': draft.supplyId,
        'quantity': addedInBuyUnit,
        'unit': buyUnit,
        'total_paid_cup': draft.totalPaidCup,
        'unit_price_cup': effectiveUnitPrice,
        'purchased_at': nowMs,
      });

      await txn.update(
        'supplies',
        {
          'previous_price_cup': prevLast > 0 ? prevLast : prevPrev,
          'last_price_cup': effectiveUnitPrice,
          'last_purchased_at': nowMs,
          'stock_quantity': newStock,
        },
        where: 'id = ?',
        whereArgs: [draft.supplyId],
      );

      await txn.insert('supply_movements', {
        'id': 'sm_pur_${purchaseId}_$nowMs',
        'supply_id': draft.supplyId,
        'kind': 'purchase',
        'delta_qty': addedInBuyUnit,
        'resulting_stock': newStock,
        'cost_impact_cup': 0,
        'purchase_id': purchaseId,
        'note': 'Compra registrada',
        'created_at': nowMs,
      });

      final updatedRows = await txn.query(
        'supplies',
        where: 'id = ?',
        whereArgs: [draft.supplyId],
        limit: 1,
      );

      return RecordedSupplyPurchaseDto(
        purchaseId: purchaseId,
        updatedSupply: SupplyDto.fromMap(updatedRows.first),
        previousLastPriceCup: prevLast,
        previousPrevPriceCup: prevPrev,
        previousPurchasedAtMs: prevAtMs,
        previousStock: prevStock,
        newStock: newStock,
      );
    });
  }

  @override
  Future<void> revertSupplyPurchase(RecordedSupplyPurchaseDto record) async {
    await _database.transaction((txn) async {
      final purRows = await txn.query(
        'supply_purchases',
        columns: ['quantity'],
        where: 'id = ?',
        whereArgs: [record.purchaseId],
        limit: 1,
      );
      final purchasedQty = purRows.isNotEmpty
          ? (purRows.first['quantity']! as num).toDouble()
          : (record.newStock - record.previousStock).clamp(
              0.0,
              double.infinity,
            );

      final supRows = await txn.query(
        'supplies',
        columns: ['stock_quantity'],
        where: 'id = ?',
        whereArgs: [record.updatedSupply.id],
        limit: 1,
      );
      final currentStock = supRows.isNotEmpty
          ? ((supRows.first['stock_quantity'] as num?)?.toDouble() ?? 0.0)
          : record.previousStock;
      final revertedStock = (currentStock - purchasedQty).clamp(
        0.0,
        double.infinity,
      );

      await txn.delete(
        'supply_purchases',
        where: 'id = ?',
        whereArgs: [record.purchaseId],
      );
      await txn.delete(
        'supply_movements',
        where: 'purchase_id = ?',
        whereArgs: [record.purchaseId],
      );
      await txn.update(
        'supplies',
        {
          'last_price_cup': record.previousLastPriceCup,
          'previous_price_cup': record.previousPrevPriceCup,
          'last_purchased_at': record.previousPurchasedAtMs,
          'stock_quantity': revertedStock,
        },
        where: 'id = ?',
        whereArgs: [record.updatedSupply.id],
      );
    });
  }

  @override
  Future<List<ExchangeRateDto>> fetchExchangeRateHistory({
    int limit = 6,
  }) async {
    final rows = await _database.db.query(
      'exchange_rates',
      orderBy: 'recorded_at DESC',
      limit: limit,
    );
    return rows.map(ExchangeRateDto.fromMap).toList();
  }

  @override
  Future<ExchangeRateDto> insertExchangeRate(int rateCupPerUsd) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final id = 'rate_$nowMs';
    await _database.db.insert('exchange_rates', {
      'id': id,
      'rate_cup_per_usd': rateCupPerUsd,
      'recorded_at': nowMs,
    });
    return ExchangeRateDto(
      id: id,
      rateCupPerUsd: rateCupPerUsd,
      recordedAtMs: nowMs,
    );
  }

  @override
  Future<List<VersionPricingOptionDto>> fetchAllVersionPricingOptions() async {
    final db = _database.db;
    final verRows = await db.rawQuery('''
      SELECT
        rv.id AS version_id,
        rv.product_id,
        rv.code AS version_code,
        rv.title AS version_title,
        rv.expected_yield,
        p.name AS product_name,
        p.default_price_cup
      FROM recipe_versions rv
      INNER JOIN products p ON p.id = rv.product_id
      ORDER BY p.sort_order ASC, rv.is_best DESC, rv.created_at DESC
    ''');

    final options = <VersionPricingOptionDto>[];
    for (final row in verRows) {
      final versionId = row['version_id']! as String;
      final expectedYield = (row['expected_yield']! as num).toInt();

      final ingCost = await _computeVersionIngredientsCost(db, versionId);
      final extras = await _fetchEstimatedExtrasCost(versionId, db: db);
      final todayBatchCost = ingCost + extras;
      final unitCost = BatchCostMath.unitCostCup(
        totalCostCup: todayBatchCost,
        goodUnits: expectedYield,
      );

      options.add(
        VersionPricingOptionDto(
          versionId: versionId,
          productId: row['product_id']! as String,
          productName: row['product_name']! as String,
          versionCode: row['version_code']! as String,
          versionTitle: row['version_title']! as String,
          expectedYield: expectedYield,
          currentPriceCup: (row['default_price_cup']! as num).toInt(),
          todayUnitCostCup: unitCost,
          todayBatchCostCup: todayBatchCost,
        ),
      );
    }
    return options;
  }

  @override
  Future<void> updateProductDefaultPrice({
    required String productId,
    required int priceCup,
  }) async {
    await _database.db.update(
      'products',
      {'default_price_cup': priceCup},
      where: 'id = ?',
      whereArgs: [productId],
    );
  }

  Future<List<RawRecipeIngredientRowDto>> _fetchRawIngredientsForVersion(
    String versionId,
  ) async {
    final db = _database.db;
    final rows = await db.rawQuery(
      '''
      SELECT
        ri.id,
        ri.supply_id,
        s.name AS supply_name,
        s.buy_unit,
        ri.quantity,
        ri.unit,
        s.last_price_cup,
        s.previous_price_cup
      FROM recipe_ingredients ri
      INNER JOIN supplies s ON s.id = ri.supply_id
      WHERE ri.version_id = ?
      ORDER BY ri.sort_order ASC
      ''',
      [versionId],
    );
    final supplyIds = rows
        .map((r) => r['supply_id']! as String)
        .toSet()
        .toList();
    final conversionsBySupply = await _loadConversionsBySupply(db, supplyIds);
    return rows.map((r) {
      final supId = r['supply_id']! as String;
      return RawRecipeIngredientRowDto(
        id: r['id']! as String,
        supplyId: supId,
        supplyName: r['supply_name']! as String,
        supplyBuyUnit: r['buy_unit']! as String,
        quantity: (r['quantity']! as num).toDouble(),
        unit: r['unit']! as String,
        lastPriceCup: (r['last_price_cup']! as num).toInt(),
        previousPriceCup: (r['previous_price_cup'] as num?)?.toInt(),
        customConversions: conversionsBySupply[supId],
      );
    }).toList();
  }

  Future<Map<String, Map<String, double>>> _loadConversionsBySupply(
    DatabaseExecutor db,
    List<String> supplyIds,
  ) async {
    if (supplyIds.isEmpty) return const {};
    final placeholders = List.filled(supplyIds.length, '?').join(',');
    final rows = await db.rawQuery(
      'SELECT supply_id, recipe_unit, units_per_buy_unit FROM supply_conversions WHERE supply_id IN ($placeholders)',
      supplyIds,
    );
    final result = <String, Map<String, double>>{};
    for (final row in rows) {
      final supId = row['supply_id']! as String;
      final unit = row['recipe_unit']! as String;
      final factor = (row['units_per_buy_unit']! as num).toDouble();
      result.putIfAbsent(supId, () => <String, double>{})[unit] = factor;
    }
    return result;
  }

  Future<int> _computeVersionIngredientsCost(
    DatabaseExecutor db,
    String versionId,
  ) async {
    final rows = await db.rawQuery(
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
    if (rows.isEmpty) return 0;
    final supplyIds = rows
        .map((r) => r['supply_id']! as String)
        .toSet()
        .toList();
    final conversionsBySupply = await _loadConversionsBySupply(db, supplyIds);
    var total = 0;
    for (final row in rows) {
      final supId = row['supply_id']! as String;
      total += SupplyCostMath.lineCostCup(
        quantity: (row['quantity']! as num).toDouble(),
        recipeUnit: row['unit']! as String,
        buyUnit: row['buy_unit']! as String,
        buyUnitPriceCup: (row['last_price_cup']! as num).toInt(),
        customConversions: conversionsBySupply[supId],
      );
    }
    return total;
  }

  Future<int> _fetchEstimatedExtrasCost(
    String versionId, {
    DatabaseExecutor? db,
  }) async {
    final executor = db ?? _database.db;
    final rows = await executor.query(
      'batches',
      columns: ['extras_cost_cup'],
      where: 'version_id = ?',
      whereArgs: [versionId],
      orderBy: 'started_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return 210;
    return (rows.first['extras_cost_cup']! as num).toInt();
  }

  Future<RecipeBookItemDto> _buildRecipeBookItem(
    Map<String, Object?> prodRow,
  ) async {
    final db = _database.db;
    final product = ProductDto.fromMap(prodRow);

    final verRows = await db.query(
      'recipe_versions',
      where: 'product_id = ?',
      whereArgs: [product.id],
      orderBy: 'is_best DESC, created_at DESC',
    );
    final batchCntRow = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM batches WHERE product_id = ?',
      [product.id],
    );
    final totalBatches = (batchCntRow.first['cnt']! as num).toInt();

    if (verRows.isEmpty) {
      return RecipeBookItemDto(
        product: product,
        bestVersionCode: 'v1',
        bestVersionTitle: '',
        bestRating: 4.0,
        versionCount: 0,
        totalBatches: totalBatches,
        bestExpectedYield: 1,
        estimatedExtrasCostCup: 0,
        bestIngredients: const [],
      );
    }

    final bestRow = verRows.first;
    final bestVersionId = bestRow['id']! as String;
    final bestSummary = await _buildVersionSummary(bestRow);
    final rawIngs = await _fetchRawIngredientsForVersion(bestVersionId);
    final extras = await _fetchEstimatedExtrasCost(bestVersionId);

    return RecipeBookItemDto(
      product: product,
      bestVersionId: bestVersionId,
      bestVersionCode: bestSummary.code,
      bestVersionTitle: bestSummary.title,
      bestRating: bestSummary.averageRating,
      versionCount: verRows.length,
      totalBatches: totalBatches,
      bestExpectedYield: bestSummary.expectedYield,
      estimatedExtrasCostCup: extras,
      bestIngredients: rawIngs,
    );
  }

  @override
  Future<List<RecipeBookItemDto>> fetchRecipeBook() async {
    final prodRows = await _database.db.query(
      'products',
      orderBy: 'sort_order ASC, name ASC',
    );
    final items = <RecipeBookItemDto>[];
    for (final row in prodRows) {
      items.add(await _buildRecipeBookItem(row));
    }
    return items;
  }

  @override
  Future<RecipeBookItemDto?> fetchRecipeBookItem(String productId) async {
    final prodRows = await _database.db.query(
      'products',
      where: 'id = ?',
      whereArgs: [productId],
      limit: 1,
    );
    if (prodRows.isEmpty) return null;
    return _buildRecipeBookItem(prodRows.first);
  }

  @override
  Future<ProductDto?> fetchProductById(String productId) async {
    final rows = await _database.db.query(
      'products',
      where: 'id = ?',
      whereArgs: [productId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return ProductDto.fromMap(rows.first);
  }

  @override
  Future<ProductDto> upsertProduct(ProductDraftDto draft) async {
    final db = _database.db;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final trimmedName = draft.name.trim();

    if (draft.id != null) {
      await db.update(
        'products',
        {
          'name': trimmedName,
          'photo_key': draft.photoKey,
          'unit_name': draft.unitName,
          'shelf_life_days': draft.shelfLifeDays,
          'default_price_cup': draft.defaultPriceCup,
        },
        where: 'id = ?',
        whereArgs: [draft.id],
      );
      final updated = await fetchProductById(draft.id!);
      return updated!;
    }

    final maxOrderRow = await db.rawQuery(
      'SELECT COALESCE(MAX(sort_order), -1) AS max_order FROM products',
    );
    final nextOrder = (maxOrderRow.first['max_order']! as num).toInt() + 1;
    final newId = 'prod_$nowMs';
    await db.insert('products', {
      'id': newId,
      'name': trimmedName,
      'photo_key': draft.photoKey,
      'unit_name': draft.unitName,
      'shelf_life_days': draft.shelfLifeDays,
      'default_price_cup': draft.defaultPriceCup,
      'sort_order': nextOrder,
    });
    return ProductDto(
      id: newId,
      name: trimmedName,
      photoKey: draft.photoKey,
      unitName: draft.unitName,
      shelfLifeDays: draft.shelfLifeDays,
      defaultPriceCup: draft.defaultPriceCup,
    );
  }

  List<String> _splitTags(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    return raw
        .split('|')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  @override
  Future<VersionFullStatsDto?> fetchVersionFullStats(String versionId) async {
    final db = _database.db;
    final verRows = await db.query(
      'recipe_versions',
      where: 'id = ?',
      whereArgs: [versionId],
      limit: 1,
    );
    if (verRows.isEmpty) return null;
    final verRow = verRows.first;
    final productId = verRow['product_id']! as String;
    final product = await fetchProductById(productId);
    if (product == null) return null;

    final summary = await _buildVersionSummary(verRow);
    final rawIngs = await _fetchRawIngredientsForVersion(versionId);
    final extras = await _fetchEstimatedExtrasCost(versionId);

    final stageRows = await db.query(
      'recipe_stages',
      where: 'version_id = ?',
      whereArgs: [versionId],
      orderBy: 'stage_index ASC',
    );
    final stages = stageRows.map(RecipeStageDto.fromMap).toList();

    final qcRows = await db.rawQuery(
      '''
      SELECT
        b.id AS batch_id,
        b.batch_number,
        b.completed_at,
        qc.good_units,
        qc.defective_units,
        qc.rating,
        qc.liked_tags,
        qc.missed_tags,
        qc.next_change_note,
        qc.voice_note_duration_sec,
        qc.has_photo
      FROM batches b
      INNER JOIN quality_checks qc ON qc.batch_id = b.id
      WHERE b.version_id = ? AND b.status = 'completed'
      ORDER BY COALESCE(b.completed_at, qc.created_at) DESC
      ''',
      [versionId],
    );

    var sumGood = 0;
    var sumDef = 0;
    final history = <VersionQualityEntryDto>[];
    for (final r in qcRows) {
      final good = (r['good_units']! as num).toInt();
      final def = (r['defective_units']! as num).toInt();
      sumGood += good;
      sumDef += def;
      history.add(
        VersionQualityEntryDto(
          batchId: r['batch_id']! as String,
          batchNumber: (r['batch_number']! as num).toInt(),
          completedAtMs:
              (r['completed_at'] as num?)?.toInt() ??
              DateTime.now().millisecondsSinceEpoch,
          goodUnits: good,
          defectiveUnits: def,
          rating: (r['rating']! as num).toInt(),
          likedTags: _splitTags(r['liked_tags'] as String?),
          missedTags: _splitTags(r['missed_tags'] as String?),
          nextChangeNote: r['next_change_note'] as String?,
          voiceDurationSec: (r['voice_note_duration_sec'] as num?)?.toInt(),
          hasPhoto: ((r['has_photo'] as num?)?.toInt() ?? 0) == 1,
        ),
      );
    }

    final totalChecked = sumGood + sumDef;
    final defectivePercent = totalChecked > 0
        ? (sumDef * 100.0) / totalChecked
        : 0.0;

    final sellAgg = await db.rawQuery(
      '''
      SELECT AVG((s.sold_at - b.completed_at) / 86400000.0) AS avg_days
      FROM sales s
      INNER JOIN batches b ON b.id = s.batch_id
      WHERE b.version_id = ? AND b.completed_at IS NOT NULL
      ''',
      [versionId],
    );
    final rawSellDays = (sellAgg.first['avg_days'] as num?)?.toDouble() ?? 0.0;
    final averageSellDays = rawSellDays < 0 ? 0.0 : rawSellDays;

    return VersionFullStatsDto(
      product: product,
      summary: summary,
      createdAtMs: (verRow['created_at']! as num).toInt(),
      estimatedExtrasCostCup: extras,
      defectivePercent: defectivePercent,
      averageSellDays: averageSellDays,
      ingredients: rawIngs,
      stages: stages,
      qualityHistory: history,
    );
  }

  @override
  Future<List<VersionFullStatsDto>> fetchMultipleVersionFullStats(
    List<String> versionIds,
  ) async {
    final result = <VersionFullStatsDto>[];
    for (final id in versionIds) {
      final stats = await fetchVersionFullStats(id);
      if (stats != null) {
        result.add(stats);
      }
    }
    return result;
  }

  @override
  Future<RecipeVersionSummaryDto> saveRecipeVersion(
    RecipeVersionDraftDto draft, {
    bool forceNewVersion = false,
  }) async {
    final db = _database.db;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final targetVersionId = draft.baseVersionId;
    var updateInPlace = false;

    if (targetVersionId != null && !forceNewVersion) {
      final cntRows = await db.rawQuery(
        'SELECT COUNT(*) AS cnt FROM batches WHERE version_id = ?',
        [targetVersionId],
      );
      final batchCount = (cntRows.first['cnt']! as num).toInt();
      if (batchCount == 0) {
        updateInPlace = true;
      }
    }

    if (updateInPlace && targetVersionId != null) {
      await _database.transaction((txn) async {
        await txn.update(
          'recipe_versions',
          {'title': draft.title.trim(), 'expected_yield': draft.expectedYield},
          where: 'id = ?',
          whereArgs: [targetVersionId],
        );
        await txn.delete(
          'recipe_ingredients',
          where: 'version_id = ?',
          whereArgs: [targetVersionId],
        );
        for (var i = 0; i < draft.ingredients.length; i++) {
          final ing = draft.ingredients[i];
          await txn.insert('recipe_ingredients', {
            'id': 'ri_${targetVersionId}_${nowMs}_$i',
            'version_id': targetVersionId,
            'supply_id': ing.supplyId,
            'quantity': ing.quantity,
            'unit': ing.unit,
            'sort_order': i,
          });
        }
        await txn.delete(
          'recipe_stages',
          where: 'version_id = ?',
          whereArgs: [targetVersionId],
        );
        for (var i = 0; i < draft.stages.length; i++) {
          final st = draft.stages[i];
          await txn.insert('recipe_stages', {
            'id': 'rs_${targetVersionId}_${nowMs}_$i',
            'version_id': targetVersionId,
            'stage_index': i + 1,
            'name': st.name.trim(),
            'temperature_note': st.temperatureNote.trim(),
            'minutes': st.minutes,
          });
        }
      });

      final updatedRows = await db.query(
        'recipe_versions',
        where: 'id = ?',
        whereArgs: [targetVersionId],
        limit: 1,
      );
      return _buildVersionSummary(updatedRows.first);
    }

    final existingRows = await db.query(
      'recipe_versions',
      columns: ['is_best'],
      where: 'product_id = ?',
      whereArgs: [draft.productId],
    );
    final nextNum = existingRows.length + 1;
    final hasBest = existingRows.any(
      (r) => (r['is_best'] as num?)?.toInt() == 1,
    );
    final newId = 'ver_${draft.productId}_${nextNum}_$nowMs';
    final code = 'v$nextNum';

    await _database.transaction((txn) async {
      await txn.insert('recipe_versions', {
        'id': newId,
        'product_id': draft.productId,
        'code': code,
        'title': draft.title.trim(),
        'expected_yield': draft.expectedYield,
        'is_best': hasBest ? 0 : 1,
        'created_at': nowMs,
      });
      for (var i = 0; i < draft.ingredients.length; i++) {
        final ing = draft.ingredients[i];
        await txn.insert('recipe_ingredients', {
          'id': 'ri_${newId}_$i',
          'version_id': newId,
          'supply_id': ing.supplyId,
          'quantity': ing.quantity,
          'unit': ing.unit,
          'sort_order': i,
        });
      }
      for (var i = 0; i < draft.stages.length; i++) {
        final st = draft.stages[i];
        await txn.insert('recipe_stages', {
          'id': 'rs_${newId}_$i',
          'version_id': newId,
          'stage_index': i + 1,
          'name': st.name.trim(),
          'temperature_note': st.temperatureNote.trim(),
          'minutes': st.minutes,
        });
      }
    });

    final createdRows = await db.query(
      'recipe_versions',
      where: 'id = ?',
      whereArgs: [newId],
      limit: 1,
    );
    return _buildVersionSummary(createdRows.first);
  }

  @override
  Future<DeleteRecipeVersionResult> deleteRecipeVersion(
    String versionId,
  ) async {
    final db = _database.db;
    final rows = await db.query(
      'recipe_versions',
      where: 'id = ?',
      whereArgs: [versionId],
      limit: 1,
    );
    if (rows.isEmpty) return DeleteRecipeVersionResult.notFound;

    final productId = rows.first['product_id']! as String;
    final wasBest = (rows.first['is_best'] as num?)?.toInt() == 1;

    final batchCount =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) AS cnt FROM batches WHERE version_id = ?',
            [versionId],
          ),
        ) ??
        0;
    if (batchCount > 0) return DeleteRecipeVersionResult.hasBatches;

    final siblingCount =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) AS cnt FROM recipe_versions WHERE product_id = ?',
            [productId],
          ),
        ) ??
        0;
    if (siblingCount <= 1) return DeleteRecipeVersionResult.lastVersion;

    await db.transaction((txn) async {
      await txn.delete(
        'recipe_versions',
        where: 'id = ?',
        whereArgs: [versionId],
      );
      // Si era la mejor, promover la más reciente restante.
      if (wasBest) {
        final others = await txn.query(
          'recipe_versions',
          columns: ['id'],
          where: 'product_id = ?',
          whereArgs: [productId],
          orderBy: 'created_at DESC',
          limit: 1,
        );
        if (others.isNotEmpty) {
          await txn.update(
            'recipe_versions',
            {'is_best': 1},
            where: 'id = ?',
            whereArgs: [others.first['id']],
          );
        }
      }
    });
    return DeleteRecipeVersionResult.deleted;
  }

  @override
  Future<Map<String, Map<String, double>>> fetchConversionsBySupplyIds(
    List<String> supplyIds,
  ) {
    return _loadConversionsBySupply(_database.db, supplyIds);
  }

  @override
  Future<SupplyDetailDto?> fetchSupplyDetail(String supplyId) async {
    final db = _database.db;
    final supRows = await db.query(
      'supplies',
      where: 'id = ?',
      whereArgs: [supplyId],
      limit: 1,
    );
    if (supRows.isEmpty) return null;
    final supply = SupplyDto.fromMap(supRows.first);

    final rateDto = await fetchLatestUsdRate();
    final usdRate = rateDto?.rateCupPerUsd ?? 980;

    final purRows = await db.query(
      'supply_purchases',
      where: 'supply_id = ?',
      whereArgs: [supplyId],
      orderBy: 'purchased_at DESC',
    );
    final purchases = purRows.map(SupplyPurchaseRecordDto.fromMap).toList();

    final convRows = await db.query(
      'supply_conversions',
      where: 'supply_id = ?',
      whereArgs: [supplyId],
      orderBy: 'id ASC',
    );
    final conversions = convRows.map(SupplyConversionDto.fromMap).toList();
    final convByUnit = {
      for (final c in conversions) c.recipeUnit: c.unitsPerBuyUnit,
    };

    final usageRows = await db.rawQuery(
      '''
      SELECT
        p.id AS product_id,
        p.name AS product_name,
        rv.id AS version_id,
        rv.code AS version_code,
        ri.quantity,
        ri.unit
      FROM recipe_ingredients ri
      INNER JOIN recipe_versions rv ON rv.id = ri.version_id
      INNER JOIN products p ON p.id = rv.product_id
      WHERE ri.supply_id = ?
      ORDER BY p.sort_order ASC, rv.is_best DESC, rv.created_at DESC
      ''',
      [supplyId],
    );

    final seenProducts = <String>{};
    final usedInRecipes = <SupplyRecipeUsageDto>[];
    final batchCapacities = <SupplyBatchCapacityDto>[];
    for (final row in usageRows) {
      final productId = row['product_id']! as String;
      if (!seenProducts.add(productId)) continue;
      final qty = (row['quantity']! as num).toDouble();
      final unit = row['unit']! as String;
      final productName = row['product_name']! as String;
      final versionId = row['version_id']! as String;
      final versionCode = row['version_code']! as String;
      final lineCost = SupplyCostMath.lineCostCup(
        quantity: qty,
        recipeUnit: unit,
        buyUnit: supply.buyUnit,
        buyUnitPriceCup: supply.lastPriceCup,
        customConversions: convByUnit,
      );
      usedInRecipes.add(
        SupplyRecipeUsageDto(
          productId: productId,
          productName: productName,
          versionId: versionId,
          versionCode: versionCode,
          quantity: qty,
          unit: unit,
          lineCostCup: lineCost,
        ),
      );
      final requiredBuyUnit = SupplyCostMath.quantityInBuyUnit(
        quantity: qty,
        recipeUnit: unit,
        buyUnit: supply.buyUnit,
        customConversions: convByUnit,
      );
      if (requiredBuyUnit > 0) {
        final batchesPossible = (supply.stockQuantity / requiredBuyUnit)
            .floor();
        batchCapacities.add(
          SupplyBatchCapacityDto(
            productId: productId,
            productName: productName,
            versionId: versionId,
            versionCode: versionCode,
            requiredPerBatchBuyUnit: requiredBuyUnit,
            estimatedBatches: batchesPossible < 0 ? 0 : batchesPossible,
          ),
        );
      }
    }

    final moveRows = await db.query(
      'supply_movements',
      where: 'supply_id = ?',
      whereArgs: [supplyId],
      orderBy: 'created_at DESC',
      limit: 25,
    );
    final movements = moveRows.map(SupplyMovementDto.fromMap).toList();

    return SupplyDetailDto(
      supply: supply,
      usdRate: usdRate,
      purchases: purchases,
      usedInRecipes: usedInRecipes,
      conversions: conversions,
      movements: movements,
      batchCapacities: batchCapacities,
    );
  }

  @override
  Future<SupplyDto> upsertSupply(SupplyDraftDto draft) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final cleanName = draft.name.trim();
    final cleanUnit = draft.buyUnit.trim();

    late final String supplyId;
    await _database.transaction((txn) async {
      if (draft.id == null) {
        supplyId = 'sup_$nowMs';
        await txn.insert('supplies', {
          'id': supplyId,
          'name': cleanName,
          'buy_unit': cleanUnit,
          'last_price_cup': draft.priceCup,
          'previous_price_cup': null,
          'last_purchased_at': draft.priceCup > 0 ? nowMs : null,
          'stock_quantity': 0.0,
          'min_stock': draft.minStock ?? 0.0,
        });
      } else {
        supplyId = draft.id!;
        final existing = await txn.query(
          'supplies',
          where: 'id = ?',
          whereArgs: [supplyId],
          limit: 1,
        );
        if (existing.isEmpty) {
          throw StateError('Insumo no encontrado: $supplyId');
        }
        final oldPrice = (existing.first['last_price_cup']! as num).toInt();
        final updates = <String, Object?>{
          'name': cleanName,
          'buy_unit': cleanUnit,
        };
        if (draft.priceCup > 0 && draft.priceCup != oldPrice) {
          updates['previous_price_cup'] = oldPrice;
          updates['last_price_cup'] = draft.priceCup;
        }
        if (draft.minStock != null) {
          updates['min_stock'] = draft.minStock!;
        }
        await txn.update(
          'supplies',
          updates,
          where: 'id = ?',
          whereArgs: [supplyId],
        );
        await txn.delete(
          'supply_conversions',
          where: 'supply_id = ?',
          whereArgs: [supplyId],
        );
      }

      for (var i = 0; i < draft.conversions.length; i++) {
        final conv = draft.conversions[i];
        if (conv.unitsPerBuyUnit <= 0) continue;
        await txn.insert('supply_conversions', {
          'id': 'sc_${supplyId}_${nowMs}_$i',
          'supply_id': supplyId,
          'recipe_unit': conv.recipeUnit.trim(),
          'units_per_buy_unit': conv.unitsPerBuyUnit,
        });
      }
    });

    final rows = await _database.db.query(
      'supplies',
      where: 'id = ?',
      whereArgs: [supplyId],
      limit: 1,
    );
    return SupplyDto.fromMap(rows.first);
  }

  @override
  Future<void> updateSupplyMinStock({
    required String supplyId,
    required double minStock,
  }) async {
    await _database.db.update(
      'supplies',
      {'min_stock': minStock < 0 ? 0.0 : minStock},
      where: 'id = ?',
      whereArgs: [supplyId],
    );
  }

  @override
  Future<StockCountResultDto> recordStockCount(StockCountDraftDto draft) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final actual = draft.actualQuantity < 0 ? 0.0 : draft.actualQuantity;

    return _database.transaction((txn) async {
      final rows = await txn.query(
        'supplies',
        where: 'id = ?',
        whereArgs: [draft.supplyId],
        limit: 1,
      );
      if (rows.isEmpty) {
        throw StateError('Insumo no encontrado: ${draft.supplyId}');
      }
      final prevStock = (rows.first['stock_quantity'] as num?)?.toDouble() ?? 0;
      final lastPriceCup = (rows.first['last_price_cup']! as num).toInt();
      final rawDelta = actual - prevStock;
      final hasDiff = rawDelta.abs() >= 0.0001;
      final delta = hasDiff ? rawDelta : 0.0;

      final String kindRaw;
      var costImpactCup = 0;
      if (!hasDiff) {
        kindRaw = 'count_ok';
      } else if (draft.reasonRaw == StockCountReason.spoiledOrSpilled.raw &&
          delta < 0) {
        kindRaw = 'count_loss';
        costImpactCup = (-delta * lastPriceCup).round();
      } else {
        kindRaw = 'count_adjust';
      }

      await txn.update(
        'supplies',
        {'stock_quantity': actual},
        where: 'id = ?',
        whereArgs: [draft.supplyId],
      );

      final defaultNote = switch (StockCountReason.fromRaw(draft.reasonRaw)) {
        StockCountReason.spoiledOrSpilled => 'Se echó a perder / derramó',
        StockCountReason.usedAtHome => 'Se usó en casa',
        StockCountReason.countingError => 'Conteo físico en almacén',
      };
      final noteText = !hasDiff
          ? 'Conteo confirmado'
          : (draft.note != null && draft.note!.trim().isNotEmpty
                ? draft.note!.trim()
                : defaultNote);

      await txn.insert('supply_movements', {
        'id': 'sm_cnt_${draft.supplyId}_$nowMs',
        'supply_id': draft.supplyId,
        'kind': kindRaw,
        'delta_qty': delta,
        'resulting_stock': actual,
        'cost_impact_cup': costImpactCup,
        'note': noteText,
        'created_at': nowMs,
      });

      return StockCountResultDto(
        supplyId: draft.supplyId,
        previousStock: prevStock,
        newStock: actual,
        deltaQty: delta,
        kindRaw: kindRaw,
        costImpactCup: costImpactCup,
      );
    });
  }

  @override
  Future<List<ShoppingListItemDto>> fetchShoppingList() async {
    final rows = await _database.db.rawQuery('''
      SELECT *
      FROM supplies
      WHERE min_stock > 0 AND stock_quantity <= min_stock
      ORDER BY (stock_quantity / min_stock) ASC, name ASC
    ''');

    return rows.map((r) {
      final currentStock = (r['stock_quantity'] as num?)?.toDouble() ?? 0.0;
      final minStock = (r['min_stock'] as num?)?.toDouble() ?? 0.0;
      final unitPrice = (r['last_price_cup']! as num).toInt();
      // Sugerir llevar al doble del mínimo para tener holgura de varias tandas.
      final target = minStock * 2;
      final rawNeed = (target - currentStock).clamp(0.5, 9999.0);
      // Redondear hacia arriba a cuartos (0,25) o enteros según el tamaño.
      final suggestedQty = rawNeed >= 3
          ? rawNeed.ceil().toDouble()
          : ((rawNeed * 4).ceil() / 4);
      final estimatedCost = (suggestedQty * unitPrice).round();
      final isCritical = currentStock <= 0 || currentStock < (minStock * 0.5);

      return ShoppingListItemDto(
        supplyId: r['id']! as String,
        supplyName: r['name']! as String,
        buyUnit: r['buy_unit']! as String,
        currentStock: currentStock,
        minStock: minStock,
        suggestedBuyQty: suggestedQty,
        unitPriceCup: unitPrice,
        estimatedCostCup: estimatedCost,
        isCritical: isCritical,
      );
    }).toList();
  }

  @override
  Future<List<BatchStockPreviewLineDto>> fetchBatchStockPreview({
    required String versionId,
    required double multiplier,
  }) async {
    final db = _database.db;
    final rawIngredients = await _fetchRawIngredientsForVersion(versionId);
    if (rawIngredients.isEmpty) return const [];

    final supplyIds = rawIngredients.map((e) => e.supplyId).toSet().toList();
    final ph = List.filled(supplyIds.length, '?').join(',');
    final supRows = await db.rawQuery(
      'SELECT id, stock_quantity, min_stock FROM supplies WHERE id IN ($ph)',
      supplyIds,
    );
    final stockBySupply = <String, ({double stock, double min})>{};
    for (final s in supRows) {
      stockBySupply[s['id']! as String] = (
        stock: (s['stock_quantity'] as num?)?.toDouble() ?? 0.0,
        min: (s['min_stock'] as num?)?.toDouble() ?? 0.0,
      );
    }

    return rawIngredients.map((ing) {
      final scaledRecipeQty = ing.quantity * multiplier;
      final deductBuy = SupplyCostMath.quantityInBuyUnit(
        quantity: scaledRecipeQty,
        recipeUnit: ing.unit,
        buyUnit: ing.supplyBuyUnit,
        customConversions: ing.customConversions,
      );
      final inv = stockBySupply[ing.supplyId];
      final currentStock = inv?.stock ?? 0.0;
      final minStock = inv?.min ?? 0.0;
      final rawAfter = currentStock - deductBuy;
      final afterStock = rawAfter < 0 ? 0.0 : rawAfter;
      final shortage = deductBuy > currentStock
          ? deductBuy - currentStock
          : 0.0;
      final isLowAfter = minStock > 0 && afterStock <= minStock;

      return BatchStockPreviewLineDto(
        supplyId: ing.supplyId,
        supplyName: ing.supplyName,
        buyUnit: ing.supplyBuyUnit,
        recipeQty: scaledRecipeQty,
        recipeUnit: ing.unit,
        deductBuyUnit: deductBuy,
        currentStock: currentStock,
        afterStock: afterStock,
        shortageBuyUnit: shortage,
        isLowAfter: isLowAfter,
      );
    }).toList();
  }

  @override
  Future<Map<String, List<SupplyBatchCapacityDto>>>
  fetchAllSupplyBatchCapacities() async {
    final db = _database.db;
    final prodRows = await db.rawQuery('''
      SELECT id, name
      FROM products
      ORDER BY sort_order ASC, name ASC
    ''');
    if (prodRows.isEmpty) return const {};

    // Versión principal por producto (mejor o más reciente).
    final mainVersions =
        <
          ({
            String productId,
            String productName,
            String versionId,
            String versionCode,
          })
        >[];
    for (final p in prodRows) {
      final pid = p['id']! as String;
      final verRows = await db.query(
        'recipe_versions',
        columns: ['id', 'code'],
        where: 'product_id = ?',
        whereArgs: [pid],
        orderBy: 'is_best DESC, created_at DESC',
        limit: 1,
      );
      if (verRows.isEmpty) continue;
      mainVersions.add((
        productId: pid,
        productName: p['name']! as String,
        versionId: verRows.first['id']! as String,
        versionCode: verRows.first['code']! as String,
      ));
    }
    if (mainVersions.isEmpty) return const {};

    final versionIds = mainVersions.map((e) => e.versionId).toList();
    final verPh = List.filled(versionIds.length, '?').join(',');
    final ingRows = await db.rawQuery('''
      SELECT
        ri.version_id,
        ri.supply_id,
        ri.quantity,
        ri.unit,
        s.buy_unit,
        s.stock_quantity
      FROM recipe_ingredients ri
      INNER JOIN supplies s ON s.id = ri.supply_id
      WHERE ri.version_id IN ($verPh)
      ''', versionIds);
    if (ingRows.isEmpty) return const {};

    final supIds = ingRows
        .map((r) => r['supply_id']! as String)
        .toSet()
        .toList();
    final conversionsBySupply = await _loadConversionsBySupply(db, supIds);

    final byVersion = <String, List<Map<String, Object?>>>{};
    for (final row in ingRows) {
      final vid = row['version_id']! as String;
      byVersion.putIfAbsent(vid, () => []).add(row);
    }

    final result = <String, List<SupplyBatchCapacityDto>>{};
    for (final target in mainVersions) {
      final rows = byVersion[target.versionId];
      if (rows == null) continue;
      for (final row in rows) {
        final sid = row['supply_id']! as String;
        final qty = (row['quantity']! as num).toDouble();
        final unit = row['unit']! as String;
        final buyUnit = row['buy_unit']! as String;
        final stock = (row['stock_quantity'] as num?)?.toDouble() ?? 0.0;
        final reqBuy = SupplyCostMath.quantityInBuyUnit(
          quantity: qty,
          recipeUnit: unit,
          buyUnit: buyUnit,
          customConversions: conversionsBySupply[sid],
        );
        if (reqBuy <= 0) continue;
        final batches = (stock / reqBuy).floor();
        result
            .putIfAbsent(sid, () => [])
            .add(
              SupplyBatchCapacityDto(
                productId: target.productId,
                productName: target.productName,
                versionId: target.versionId,
                versionCode: target.versionCode,
                requiredPerBatchBuyUnit: reqBuy,
                estimatedBatches: batches < 0 ? 0 : batches,
              ),
            );
      }
    }
    return result;
  }
}
