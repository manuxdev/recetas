import 'dart:async';

import 'package:recetas/data/datasource/dashboard/datasources.dart';
import 'package:recetas/domain/model/dashboard/models.dart';
import 'package:recetas/domain/repository/dashboard/repositories.dart';

/// Implementación del repositorio de Inicio.
class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this._datasource);

  final DashboardDt _datasource;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get watchChanges => _changes.stream;

  @override
  Future<DashboardSnapshot> loadSnapshot(DashboardPeriod period) async {
    final dto = await _datasource.fetchSnapshot(period);
    return dto.toDomain();
  }

  @override
  Future<void> dismissAlert(String alertKey) async {
    await _datasource.insertDismissedAlert(alertKey);
    if (!_changes.isClosed) {
      _changes.add(null);
    }
  }

  @override
  Future<ReportsSnapshot> loadReports(ReportPeriod period) async {
    final dto = await _datasource.fetchReports(period);
    return dto.toDomain();
  }

  @override
  void dispose() {
    if (!_changes.isClosed) {
      _changes.close();
    }
  }
}
