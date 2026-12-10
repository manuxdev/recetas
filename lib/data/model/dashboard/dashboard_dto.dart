import 'package:recetas/data/model/batch/models.dart';
import 'package:recetas/domain/model/dashboard/models.dart';

class DashboardAlertDto {
  const DashboardAlertDto({
    required this.key,
    required this.kind,
    this.group = DashboardAlertGroup.today,
    this.actionKind = DashboardAlertAction.reviewBatch,
    required this.lead,
    required this.body,
    this.why = '',
    this.targetBatchId,
    this.targetSellingPointId,
    this.targetProductId,
    this.targetSupplyId,
    this.suggestedUnits,
  });

  final String key;
  final DashboardAlertKind kind;
  final DashboardAlertGroup group;
  final DashboardAlertAction actionKind;
  final String lead;
  final String body;
  final String why;
  final String? targetBatchId;
  final String? targetSellingPointId;
  final String? targetProductId;
  final String? targetSupplyId;
  final int? suggestedUnits;

  DashboardAlert toDomain() {
    return DashboardAlert(
      key: key,
      kind: kind,
      group: group,
      actionKind: actionKind,
      lead: lead,
      body: body,
      why: why,
      targetBatchId: targetBatchId,
      targetSellingPointId: targetSellingPointId,
      targetProductId: targetProductId,
      targetSupplyId: targetSupplyId,
      suggestedUnits: suggestedUnits,
    );
  }
}

/// DTO de métricas agregadas para la pantalla Inicio (S10).
class DashboardSnapshotDto {
  const DashboardSnapshotDto({
    required this.period,
    required this.hasAnyBatches,
    required this.hasSupplies,
    required this.hasProducts,
    required this.realProfitCup,
    required this.pocketCup,
    required this.pocketTone,
    required this.unitsOnStreet,
    required this.amountOwedCup,
    required this.batchesInPeriod,
    required this.unitsSoldInPeriod,
    required this.usdRate,
    this.activeOvenBatch,
    this.alerts = const [],
  });

  final DashboardPeriod period;
  final bool hasAnyBatches;
  final bool hasSupplies;
  final bool hasProducts;
  final int realProfitCup;
  final int pocketCup;
  final PocketTone pocketTone;
  final int unitsOnStreet;
  final int amountOwedCup;
  final int batchesInPeriod;
  final int unitsSoldInPeriod;
  final int usdRate;
  final BatchDto? activeOvenBatch;
  final List<DashboardAlertDto> alerts;

  DashboardSnapshot toDomain() {
    return DashboardSnapshot(
      period: period,
      hasAnyBatches: hasAnyBatches,
      hasSupplies: hasSupplies,
      hasProducts: hasProducts,
      realProfitCup: realProfitCup,
      pocketCup: pocketCup,
      pocketTone: pocketTone,
      unitsOnStreet: unitsOnStreet,
      amountOwedCup: amountOwedCup,
      batchesInPeriod: batchesInPeriod,
      unitsSoldInPeriod: unitsSoldInPeriod,
      usdRate: usdRate,
      activeOvenBatch: activeOvenBatch?.toDomain(),
      alerts: alerts.map((e) => e.toDomain()).toList(),
    );
  }
}

/// DTO de fila de desglose para S12 Reportes.
class ReportBreakdownRowDto {
  const ReportBreakdownRowDto({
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

  ReportBreakdownRow toDomain() {
    return ReportBreakdownRow(
      title: title,
      subtitle: subtitle,
      profitCup: profitCup,
      ratio: ratio,
      isLossSummary: isLossSummary,
    );
  }
}

/// DTO consolidado de métricas y desgloses para S12 Reportes.
class ReportsSnapshotDto {
  const ReportsSnapshotDto({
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
  final List<ReportBreakdownRowDto> byProduct;
  final List<ReportBreakdownRowDto> byBatch;
  final List<ReportBreakdownRowDto> byPlace;

  ReportsSnapshot toDomain() {
    return ReportsSnapshot(
      period: period,
      realProfitCup: realProfitCup,
      pocketCup: pocketCup,
      pocketTone: pocketTone,
      byProduct: byProduct.map((e) => e.toDomain()).toList(),
      byBatch: byBatch.map((e) => e.toDomain()).toList(),
      byPlace: byPlace.map((e) => e.toDomain()).toList(),
    );
  }
}
