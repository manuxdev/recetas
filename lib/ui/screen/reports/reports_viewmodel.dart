import 'dart:async';

import 'package:recetas/domain/model/dashboard/models.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/commerce/repositories.dart';
import 'package:recetas/domain/repository/dashboard/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de S12 Reportes (Ganancia real vs Bolsillo y desgloses).
class ReportsViewModel extends BaseViewModel with NavigatorMixin {
  ReportsViewModel(
    this._dashboardRepository,
    this._batchRepository,
    this._commerceRepository,
    this._catalogRepository,
  ) {
    _subs.add(_batchRepository.watchChanges.listen((_) => unawaited(load())));
    _subs.add(
      _commerceRepository.watchChanges.listen((_) => unawaited(load())),
    );
    _subs.add(_catalogRepository.watchChanges.listen((_) => unawaited(load())));
  }

  final DashboardRepository _dashboardRepository;
  final BatchRepository _batchRepository;
  final CommerceRepository _commerceRepository;
  final CatalogRepository _catalogRepository;

  final List<StreamSubscription<void>> _subs = [];

  ReportPeriod _period = ReportPeriod.week;
  ReportBreakdownBy _breakdownBy = ReportBreakdownBy.product;
  ReportsSnapshot? _snapshot;
  bool _hasError = false;

  ReportPeriod get period => _period;
  ReportBreakdownBy get breakdownBy => _breakdownBy;
  ReportsSnapshot? get snapshot => _snapshot;
  bool get hasLoaded => _snapshot != null;
  @override
  bool get hasError => _hasError;

  List<ReportBreakdownRow> get activeRows {
    final snap = _snapshot;
    if (snap == null) return const [];
    return switch (_breakdownBy) {
      ReportBreakdownBy.product => snap.byProduct,
      ReportBreakdownBy.batch => snap.byBatch,
      ReportBreakdownBy.place => snap.byPlace,
    };
  }

  Future<void> init() => load();

  Future<void> load() async {
    _hasError = false;
    notifyListeners();
    try {
      final snap = await runBusyFuture(
        _dashboardRepository.loadReports(_period),
      );
      _snapshot = snap;
      notifyListeners();
    } catch (_) {
      _hasError = true;
      notifyListeners();
    }
  }

  Future<void> setPeriod(ReportPeriod period) async {
    if (_period == period) return;
    _period = period;
    await load();
  }

  void setBreakdownBy(ReportBreakdownBy by) {
    if (_breakdownBy == by) return;
    _breakdownBy = by;
    notifyListeners();
  }

  void goBack() => navigationService.back();

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    super.dispose();
  }
}
