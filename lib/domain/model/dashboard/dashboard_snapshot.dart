import 'package:recetas/domain/model/batch/models.dart';

enum DashboardPeriod { week, month }

enum PocketTone { stockInvestment, marginLoss, healthy }

enum DashboardAlertKind { freshness, collection, priceTip, pendingQc, lowStock }

enum DashboardAlertGroup { today, tips, prices, shopping }

enum DashboardAlertAction {
  reviewBatch,
  settlePlace,
  openCalculator,
  deliverPlace,
  openPurchase,
  openShoppingList,
}

/// Aviso o consejo accionable mostrado en Inicio (S10) y Avisos y consejos (S11).
class DashboardAlert {
  const DashboardAlert({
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
}

/// Fotografía completa de métricas y estado diario para Inicio (S10).
class DashboardSnapshot {
  const DashboardSnapshot({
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
  final Batch? activeOvenBatch;
  final List<DashboardAlert> alerts;
}
