import 'package:recetas/domain/model/commerce/place_models.dart';
import 'package:recetas/domain/model/commerce/sale_models.dart';

/// Período visible en la pestaña Ventas (S30).
enum SalesFeedPeriod { today, week }

/// Tipo de movimiento en el historial de Ventas (S30).
enum SalesActivityKind { homeSale, settlement, loss }

/// Fila del historial diario de Ventas, cuadres y pérdidas (S30).
class SalesActivityItem {
  const SalesActivityItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.amountCup,
    required this.timestamp,
    this.paymentMethod,
  });

  final String id;
  final SalesActivityKind kind;
  final String title;
  final String subtitle;
  final int amountCup;
  final DateTime timestamp;
  final PaymentMethod? paymentMethod;
}

/// Resumen consolidado para la pestaña Ventas (S30).
class SalesOverview {
  const SalesOverview({
    required this.period,
    required this.hasAnySalesOrDeliveries,
    required this.totalHomeUnitsAvailable,
    this.primaryHomeProductName,
    this.primaryHomeProductUnits = 0,
    required this.moneyInCup,
    required this.unitsSold,
    required this.profitCup,
    required this.placesCount,
    required this.unitsOnStreet,
    required this.amountOwedCup,
    required this.placesAlertCount,
    required this.sellingPoints,
    required this.items,
  });

  final SalesFeedPeriod period;
  final bool hasAnySalesOrDeliveries;
  final int totalHomeUnitsAvailable;
  final String? primaryHomeProductName;
  final int primaryHomeProductUnits;
  final int moneyInCup;
  final int unitsSold;
  final int profitCup;
  final int placesCount;
  final int unitsOnStreet;
  final int amountOwedCup;
  final int placesAlertCount;
  final List<SellingPointSummary> sellingPoints;
  final List<SalesActivityItem> items;
}
