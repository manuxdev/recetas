import 'package:sqflite/sqflite.dart';

/// Contrato de acceso a la base de datos SQLite local.
/// Ninguna capa fuera de `data/datasource/` debe importar ni usar [Database].
abstract class LocalDatabaseDt {
  Database get db;

  Future<void> init();

  Future<T> transaction<T>(Future<T> Function(Transaction txn) action);

  Future<void> clearAllData();

  /// Hay productos, insumos, ventas u otra actividad del usuario.
  Future<bool> hasBusinessData();

  /// Copia de seguridad previa a cargar el sample de la guía.
  Future<void> backupBeforeSample();

  Future<bool> hasBackupBeforeSample();

  /// Restaura la copia y la elimina.
  Future<void> restoreBackupBeforeSample();

  Future<void> deleteBackupBeforeSample();

  Future<void> close();
}
