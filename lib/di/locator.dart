import 'package:get_it/get_it.dart';
import 'package:recetas/data/datasource/local/datasources.dart';
import 'package:recetas/di/app.locator.dart';
import 'package:recetas/di/data.locator.dart';
import 'package:recetas/di/domain.locator.dart';
import 'package:recetas/di/view.locator.dart';
import 'package:sqflite/sqflite.dart';

/// Instancia global de GetIt para toda la aplicación.
final GetIt getIt = GetIt.instance;

/// Inicializa la inyección de dependencias en el orden estricto de capas:
/// infraestructura de app -> datos -> dominio -> presentación.
Future<void> initializeDI({DatabaseFactory? dbFactory, String? dbPath}) async {
  appLocator();
  await dataLocator(dbFactory: dbFactory, dbPath: dbPath);
  domainLocator();
  viewLocator();
}

/// Cierra la base local si está abierta y limpia todos los registros de GetIt.
Future<void> resetDI() async {
  if (getIt.isRegistered<LocalDatabaseDt>()) {
    await getIt<LocalDatabaseDt>().close();
  }
  await getIt.reset();
}
