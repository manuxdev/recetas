import 'package:recetas/domain/model/dashboard/dashboard_snapshot.dart';

/// Período seleccionable en Reportes (S12).
enum ReportPeriod { week, month, previousMonth }

/// Eje de desglose de rentabilidad en Reportes (S12).
enum ReportBreakdownBy { product, batch, place }

/// Fila individual de ganancia o pérdida dentro de S12 Reportes.
class ReportBreakdownRow {
  const ReportBreakdownRow({
    required this.title,
    required this.subtitle,
    required this.profitCup,
    required this.ratio,
    this.isLossSummary = false,
  });

  final String title;
  final String subtitle;
  final int profitCup;
  final double ratio;
  final bool isLossSummary;
}

/// Fotografía completa para S12 Reportes en el período elegido.
class ReportsSnapshot {
  const ReportsSnapshot({
    required this.period,
    required this.realProfitCup,
    required this.pocketCup,
    required this.pocketTone,
    required this.byProduct,
    required this.byBatch,
    required this.byPlace,
  });

  final ReportPeriod period;
  final int realProfitCup;
  final int pocketCup;
  final PocketTone pocketTone;
  final List<ReportBreakdownRow> byProduct;
  final List<ReportBreakdownRow> byBatch;
  final List<ReportBreakdownRow> byPlace;
}
