import 'package:recetas/domain/model/dashboard/models.dart';

/// Contrato de dominio para consultar los indicadores de Inicio y descartar avisos.
abstract class DashboardRepository {
  /// Emite una señal cuando cambia el estado propio del tablero (p. ej. avisos descartados).
  Stream<void> get watchChanges;

  Future<DashboardSnapshot> loadSnapshot(DashboardPeriod period);

  Future<void> dismissAlert(String alertKey);

  Future<ReportsSnapshot> loadReports(ReportPeriod period);

  void dispose();
}
