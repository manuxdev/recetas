import 'package:recetas/domain/model/catalog/unit_converter.dart';

/// Fórmulas puras y consistentes para conversión de insumos, costo por tanda y redondeo.
abstract final class SupplyCostMath {
  /// Factor multiplicador para convertir una cantidad en [recipeUnit] a [buyUnit],
  /// priorizando equivalencias personalizadas del insumo (`unitsPerBuyUnit`) y
  /// cayendo a [UnitConverter] cuando no hay una personalizada.
  static double toBuyUnitFactor({
    required String recipeUnit,
    required String buyUnit,
    Map<String, double>? customConversions,
  }) {
    final normRecipe = recipeUnit.trim();
    final normBuy = buyUnit.trim();
    if (normRecipe == normBuy) return 1.0;

    if (customConversions != null && customConversions.isNotEmpty) {
      final direct = customConversions[normRecipe];
      if (direct != null && direct > 0) {
        return 1.0 / direct;
      }
      final lowerRecipe = normRecipe.toLowerCase();
      for (final entry in customConversions.entries) {
        if (entry.key.trim().toLowerCase() == lowerRecipe && entry.value > 0) {
          return 1.0 / entry.value;
        }
      }
    }

    return UnitConverter.toBuyUnitFactor(
      recipeUnit: normRecipe,
      buyUnit: normBuy,
    );
  }

  /// Convierte [quantity] en [recipeUnit] a cantidad equivalente en [buyUnit].
  static double quantityInBuyUnit({
    required double quantity,
    required String recipeUnit,
    required String buyUnit,
    Map<String, double>? customConversions,
  }) {
    final factor = toBuyUnitFactor(
      recipeUnit: recipeUnit,
      buyUnit: buyUnit,
      customConversions: customConversions,
    );
    return quantity * factor;
  }

  /// Calcula el costo en CUP (redondeado al entero más cercano) de [quantity]
  /// en [recipeUnit] dado el precio por [buyUnit].
  static int lineCostCup({
    required double quantity,
    required String recipeUnit,
    required String buyUnit,
    required int buyUnitPriceCup,
    Map<String, double>? customConversions,
  }) {
    final qtyInBuy = quantityInBuyUnit(
      quantity: quantity,
      recipeUnit: recipeUnit,
      buyUnit: buyUnit,
      customConversions: customConversions,
    );
    return (qtyInBuy * buyUnitPriceCup).round();
  }
}

/// Fórmulas de costo proporcional de tandas para evitar derivas por redondeo unitario.
abstract final class BatchCostMath {
  /// Costo unitario redondeado solo para mostrar en pantalla (`unitCostCup`).
  static int unitCostCup({required int totalCostCup, required int goodUnits}) {
    if (goodUnits <= 0 || totalCostCup <= 0) return 0;
    return (totalCostCup / goodUnits).round();
  }

  /// Costo proporcional exacto de [units] unidades sobre una tanda de [totalCostCup]
  /// repartida entre [goodUnits] unidades buenas (`round(units * total / good)`).
  static int proportionalCostCup({
    required int units,
    required int totalCostCup,
    required int goodUnits,
  }) {
    if (units <= 0 || goodUnits <= 0 || totalCostCup <= 0) return 0;
    return ((units * totalCostCup) / goodUnits).round();
  }
}

/// Fórmulas de redondeo de precios de venta a múltiplos de 5 CUP.
abstract final class PriceMath {
  /// Redondea al múltiplo de 5 CUP más cercano (mínimo 5 CUP).
  static int roundToFiveNearest(int value) {
    if (value <= 5) return 5;
    return ((value + 2) ~/ 5) * 5;
  }

  /// Redondea hacia arriba al siguiente múltiplo de 5 CUP (`>= value`, mínimo 5 CUP).
  static int roundToFiveCeil(int value) {
    if (value <= 5) return 5;
    return ((value + 4) ~/ 5) * 5;
  }
}
