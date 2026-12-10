import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:recetas/data/datasource/local/local_database_datasource.dart';
import 'package:sqflite/sqflite.dart';

/// Implementación SQLite de [LocalDatabaseDt].
/// Permite inyectar [databaseFactory] y [databasePath] para pruebas en memoria.
class LocalDatabaseImplDt implements LocalDatabaseDt {
  LocalDatabaseImplDt({DatabaseFactory? databaseFactory, String? databasePath})
    : _customFactory = databaseFactory,
      _customPath = databasePath;

  static const String _dbName = 'recetas.db';
  static const int _dbVersion = 6;
  static const String _backupSuffix = '.pre_sample';

  final DatabaseFactory? _customFactory;
  final String? _customPath;

  Database? _db;
  String? _resolvedPath;

  @override
  Database get db {
    final instance = _db;
    if (instance == null || !instance.isOpen) {
      throw StateError(
        'LocalDatabaseImplDt no fue inicializada; llama a init() primero.',
      );
    }
    return instance;
  }

  @override
  Future<void> init() async {
    if (_db != null && _db!.isOpen) return;

    final factory = _customFactory ?? databaseFactory;
    final path =
        _customPath ?? p.join(await factory.getDatabasesPath(), _dbName);
    _resolvedPath = path;

    _db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _dbVersion,
        onConfigure: (database) async {
          await database.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
  }

  Future<void> _onUpgrade(
    Database database,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _createV2Tables(database);
    }
    if (oldVersion < 3) {
      await _createV3Changes(database);
    }
    if (oldVersion < 4) {
      await _createV4Changes(database);
    }
    if (oldVersion < 5) {
      await _createV5Changes(database);
    }
    if (oldVersion < 6) {
      await _createV6Changes(database);
    }
  }

  Future<void> _onCreate(Database database, int version) async {
    await database.execute('''
      CREATE TABLE exchange_rates (
        id TEXT PRIMARY KEY,
        rate_cup_per_usd INTEGER NOT NULL,
        recorded_at INTEGER NOT NULL
      )
    ''');

    await database.execute('''
      CREATE TABLE supplies (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        buy_unit TEXT NOT NULL,
        last_price_cup INTEGER NOT NULL,
        previous_price_cup INTEGER,
        last_purchased_at INTEGER,
        stock_quantity REAL NOT NULL DEFAULT 0,
        min_stock REAL NOT NULL DEFAULT 0
      )
    ''');

    await database.execute('''
      CREATE TABLE supply_purchases (
        id TEXT PRIMARY KEY,
        supply_id TEXT NOT NULL REFERENCES supplies(id) ON DELETE CASCADE,
        quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        total_paid_cup INTEGER NOT NULL,
        unit_price_cup INTEGER NOT NULL,
        purchased_at INTEGER NOT NULL
      )
    ''');

    await database.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        photo_key TEXT,
        unit_name TEXT NOT NULL,
        shelf_life_days INTEGER NOT NULL,
        default_price_cup INTEGER NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await database.execute('''
      CREATE TABLE recipe_versions (
        id TEXT PRIMARY KEY,
        product_id TEXT NOT NULL REFERENCES products(id) ON DELETE CASCADE,
        code TEXT NOT NULL,
        title TEXT NOT NULL,
        expected_yield INTEGER NOT NULL,
        is_best INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL
      )
    ''');

    await database.execute('''
      CREATE TABLE recipe_ingredients (
        id TEXT PRIMARY KEY,
        version_id TEXT NOT NULL REFERENCES recipe_versions(id) ON DELETE CASCADE,
        supply_id TEXT NOT NULL REFERENCES supplies(id),
        quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await database.execute('''
      CREATE TABLE recipe_stages (
        id TEXT PRIMARY KEY,
        version_id TEXT NOT NULL REFERENCES recipe_versions(id) ON DELETE CASCADE,
        stage_index INTEGER NOT NULL,
        name TEXT NOT NULL,
        temperature_note TEXT NOT NULL,
        minutes INTEGER NOT NULL
      )
    ''');

    await database.execute('''
      CREATE TABLE batches (
        id TEXT PRIMARY KEY,
        product_id TEXT NOT NULL REFERENCES products(id),
        version_id TEXT NOT NULL REFERENCES recipe_versions(id),
        batch_number INTEGER NOT NULL,
        multiplier REAL NOT NULL DEFAULT 1.0,
        expected_units INTEGER NOT NULL,
        status TEXT NOT NULL,
        current_stage_index INTEGER NOT NULL DEFAULT 0,
        stage_started_at INTEGER,
        stage_ends_at INTEGER,
        started_at INTEGER NOT NULL,
        finished_baking_at INTEGER,
        completed_at INTEGER,
        ingredients_cost_cup INTEGER NOT NULL,
        extras_cost_cup INTEGER NOT NULL,
        total_cost_cup INTEGER NOT NULL
      )
    ''');

    await database.execute('''
      CREATE TABLE batch_ingredients (
        id TEXT PRIMARY KEY,
        batch_id TEXT NOT NULL REFERENCES batches(id) ON DELETE CASCADE,
        supply_id TEXT,
        supply_name TEXT NOT NULL,
        quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        frozen_unit_price_cup INTEGER NOT NULL,
        line_cost_cup INTEGER NOT NULL
      )
    ''');

    await database.execute('''
      CREATE TABLE batch_extra_costs (
        id TEXT PRIMARY KEY,
        batch_id TEXT NOT NULL REFERENCES batches(id) ON DELETE CASCADE,
        label TEXT NOT NULL,
        amount_cup INTEGER NOT NULL
      )
    ''');

    await database.execute('''
      CREATE TABLE batch_stages (
        id TEXT PRIMARY KEY,
        batch_id TEXT NOT NULL REFERENCES batches(id) ON DELETE CASCADE,
        stage_index INTEGER NOT NULL,
        name TEXT NOT NULL,
        temperature_note TEXT NOT NULL,
        minutes INTEGER NOT NULL
      )
    ''');

    await database.execute('''
      CREATE TABLE quality_checks (
        batch_id TEXT PRIMARY KEY REFERENCES batches(id) ON DELETE CASCADE,
        good_units INTEGER NOT NULL,
        defective_units INTEGER NOT NULL,
        rating INTEGER NOT NULL,
        liked_tags TEXT NOT NULL,
        missed_tags TEXT NOT NULL,
        next_change_note TEXT,
        voice_note_duration_sec INTEGER,
        voice_note_path TEXT,
        voice_bars_json TEXT,
        has_photo INTEGER NOT NULL DEFAULT 0,
        photo_path TEXT,
        created_at INTEGER NOT NULL
      )
    ''');

    await database.execute('''
      CREATE TABLE selling_points (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        icon_key TEXT NOT NULL DEFAULT 'storefront',
        phone TEXT,
        pays_on_delivery INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await database.execute('''
      CREATE TABLE deliveries (
        id TEXT PRIMARY KEY,
        selling_point_id TEXT NOT NULL REFERENCES selling_points(id),
        batch_id TEXT NOT NULL REFERENCES batches(id),
        product_id TEXT NOT NULL REFERENCES products(id),
        units_delivered INTEGER NOT NULL,
        unit_price_cup INTEGER NOT NULL,
        delivered_at INTEGER NOT NULL
      )
    ''');

    await database.execute('''
      CREATE TABLE settlements (
        id TEXT PRIMARY KEY,
        selling_point_id TEXT NOT NULL REFERENCES selling_points(id),
        delivery_id TEXT REFERENCES deliveries(id),
        units_sold INTEGER NOT NULL,
        units_lost INTEGER NOT NULL,
        units_returned INTEGER NOT NULL DEFAULT 0,
        expected_amount_cup INTEGER NOT NULL,
        received_amount_cup INTEGER NOT NULL,
        settled_at INTEGER NOT NULL
      )
    ''');

    await database.execute('''
      CREATE TABLE sales (
        id TEXT PRIMARY KEY,
        sale_group_id TEXT,
        batch_id TEXT NOT NULL REFERENCES batches(id),
        product_id TEXT NOT NULL REFERENCES products(id),
        units_sold INTEGER NOT NULL,
        total_amount_cup INTEGER NOT NULL,
        payment_method TEXT NOT NULL,
        sold_at INTEGER NOT NULL
      )
    ''');

    await database.execute('''
      CREATE TABLE losses (
        id TEXT PRIMARY KEY,
        batch_id TEXT NOT NULL REFERENCES batches(id),
        product_id TEXT NOT NULL REFERENCES products(id),
        selling_point_id TEXT,
        units_lost INTEGER NOT NULL,
        reason TEXT NOT NULL,
        recorded_at INTEGER NOT NULL
      )
    ''');

    await database.execute('''
      CREATE TABLE dismissed_alerts (
        alert_key TEXT PRIMARY KEY,
        dismissed_at INTEGER NOT NULL
      )
    ''');

    await _createV2Tables(database);
    await _createV3Changes(database);
    await _createV4Changes(database);
    await _createV5Changes(database);
    await _createV6Changes(database);
  }

  /// Incorpora la pausa del temporizador de horno (S24).
  Future<void> _createV6Changes(Database database) async {
    final cols = await database.rawQuery('PRAGMA table_info(batches)');
    if (!cols.any((c) => c['name'] == 'stage_paused_at')) {
      await database.execute(
        'ALTER TABLE batches ADD COLUMN stage_paused_at INTEGER',
      );
    }
  }

  /// Crea tablas incorporadas en la versión 2 (equivalencias y precios por lugar).
  Future<void> _createV2Tables(Database database) async {
    await database.execute('''
      CREATE TABLE IF NOT EXISTS supply_conversions (
        id TEXT PRIMARY KEY,
        supply_id TEXT NOT NULL REFERENCES supplies(id) ON DELETE CASCADE,
        recipe_unit TEXT NOT NULL,
        units_per_buy_unit REAL NOT NULL
      )
    ''');

    await database.execute('''
      CREATE TABLE IF NOT EXISTS selling_point_prices (
        selling_point_id TEXT NOT NULL REFERENCES selling_points(id) ON DELETE CASCADE,
        product_id TEXT NOT NULL REFERENCES products(id) ON DELETE CASCADE,
        unit_price_cup INTEGER NOT NULL,
        PRIMARY KEY (selling_point_id, product_id)
      )
    ''');
  }

  /// Incorpora tabla de cambios/percances de tanda (S29) y columna de grupo de venta (S32/S33).
  Future<void> _createV3Changes(Database database) async {
    await database.execute('''
      CREATE TABLE IF NOT EXISTS batch_events (
        id TEXT PRIMARY KEY,
        batch_id TEXT NOT NULL REFERENCES batches(id) ON DELETE CASCADE,
        kind TEXT NOT NULL,
        supply_id TEXT,
        supply_name TEXT,
        unit TEXT,
        delta_value REAL NOT NULL,
        base_value REAL,
        cost_delta_cup INTEGER NOT NULL,
        units_delta INTEGER NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');

    final saleCols = await database.rawQuery('PRAGMA table_info(sales)');
    final hasSaleGroup = saleCols.any((c) => c['name'] == 'sale_group_id');
    if (!hasSaleGroup) {
      await database.execute('ALTER TABLE sales ADD COLUMN sale_group_id TEXT');
    }
  }

  /// Incorpora ruta persistida del archivo de nota de voz real en control de calidad (S25/S27).
  Future<void> _createV4Changes(Database database) async {
    final qcCols = await database.rawQuery('PRAGMA table_info(quality_checks)');
    final hasVoicePath = qcCols.any((c) => c['name'] == 'voice_note_path');
    if (!hasVoicePath) {
      await database.execute(
        'ALTER TABLE quality_checks ADD COLUMN voice_note_path TEXT',
      );
    }
  }

  /// Incorpora control de almacén (stock y mínimo por insumo + historial de movimientos).
  Future<void> _createV5Changes(Database database) async {
    final supCols = await database.rawQuery('PRAGMA table_info(supplies)');
    final hasStock = supCols.any((c) => c['name'] == 'stock_quantity');
    if (!hasStock) {
      await database.execute(
        'ALTER TABLE supplies ADD COLUMN stock_quantity REAL NOT NULL DEFAULT 0',
      );
    }
    final hasMinStock = supCols.any((c) => c['name'] == 'min_stock');
    if (!hasMinStock) {
      await database.execute(
        'ALTER TABLE supplies ADD COLUMN min_stock REAL NOT NULL DEFAULT 0',
      );
    }

    await database.execute('''
      CREATE TABLE IF NOT EXISTS supply_movements (
        id TEXT PRIMARY KEY,
        supply_id TEXT NOT NULL REFERENCES supplies(id) ON DELETE CASCADE,
        kind TEXT NOT NULL,
        delta_qty REAL NOT NULL,
        resulting_stock REAL NOT NULL,
        cost_impact_cup INTEGER NOT NULL DEFAULT 0,
        batch_id TEXT,
        purchase_id TEXT,
        note TEXT,
        created_at INTEGER NOT NULL
      )
    ''');
    await database.execute('''
      CREATE INDEX IF NOT EXISTS idx_supply_movements_supply_time
      ON supply_movements (supply_id, created_at DESC)
    ''');
  }

  @override
  Future<T> transaction<T>(Future<T> Function(Transaction txn) action) {
    return db.transaction(action);
  }

  @override
  Future<void> clearAllData() async {
    await db.transaction((txn) async {
      const tables = [
        'dismissed_alerts',
        'losses',
        'sales',
        'settlements',
        'deliveries',
        'selling_point_prices',
        'selling_points',
        'quality_checks',
        'batch_events',
        'batch_stages',
        'batch_extra_costs',
        'batch_ingredients',
        'batches',
        'recipe_stages',
        'recipe_ingredients',
        'recipe_versions',
        'products',
        'supply_movements',
        'supply_conversions',
        'supply_purchases',
        'supplies',
        'exchange_rates',
      ];
      for (final table in tables) {
        await txn.delete(table);
      }
    });
  }

  @override
  Future<bool> hasBusinessData() async {
    final database = db;
    const probes = <String>[
      'products',
      'supplies',
      'batches',
      'sales',
      'deliveries',
      'selling_points',
      'supply_purchases',
    ];
    for (final table in probes) {
      final rows = await database.rawQuery('SELECT 1 FROM $table LIMIT 1');
      if (rows.isNotEmpty) return true;
    }
    return false;
  }

  bool get _supportsFileBackup {
    final path = _resolvedPath;
    return path != null && path.isNotEmpty && path != ':memory:';
  }

  String? get _backupPath {
    final path = _resolvedPath;
    if (path == null) return null;
    return '$path$_backupSuffix';
  }

  @override
  Future<void> backupBeforeSample() async {
    if (!_supportsFileBackup) return;
    final path = _resolvedPath!;
    final backupPath = _backupPath!;
    // No sobrescribe un backup previo (protege datos reales).
    if (await File(backupPath).exists()) return;

    // Cerrar fuerza checkpoint del WAL sobre el archivo principal.
    await close();
    final source = File(path);
    if (await source.exists()) {
      await source.copy(backupPath);
    }
    await init();
  }

  @override
  Future<bool> hasBackupBeforeSample() async {
    final backupPath = _backupPath;
    if (backupPath == null) return false;
    return File(backupPath).exists();
  }

  @override
  Future<void> restoreBackupBeforeSample() async {
    if (!_supportsFileBackup) {
      await clearAllData();
      return;
    }
    final path = _resolvedPath!;
    final backupPath = _backupPath!;
    final backup = File(backupPath);
    if (!await backup.exists()) {
      await clearAllData();
      return;
    }

    await close();
    await _deleteDbFiles(path);
    await backup.copy(path);
    await backup.delete();
    await init();
  }

  @override
  Future<void> deleteBackupBeforeSample() async {
    final backupPath = _backupPath;
    if (backupPath == null) return;
    final backup = File(backupPath);
    if (await backup.exists()) {
      await backup.delete();
    }
  }

  Future<void> _deleteDbFiles(String path) async {
    for (final filePath in [path, '$path-wal', '$path-shm']) {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  @override
  Future<void> close() async {
    final instance = _db;
    _db = null;
    if (instance != null && instance.isOpen) {
      await instance.close();
    }
  }
}
