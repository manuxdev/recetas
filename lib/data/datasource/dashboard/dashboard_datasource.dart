import 'package:recetas/data/model/dashboard/models.dart';
import 'package:recetas/domain/model/dashboard/models.dart';

/// Contrato de consulta agregada para la pantalla Inicio.
abstract class DashboardDt {
  Future<DashboardSnapshotDto> fetchSnapshot(DashboardPeriod period);

  Future<void> insertDismissedAlert(String alertKey);

  Future<ReportsSnapshotDto> fetchReports(ReportPeriod period);
}
