/// Conversor ligero entre unidades de receta y unidades de compra de insumos.
abstract final class UnitConverter {
  /// Unidades disponibles al editar ingredientes de una receta (S43).
  static const List<String> recipeUnits = [
    'lb',
    'oz',
    'g',
    'kg',
    'taza',
    'cda',
    'L',
    'ml',
    'u',
    'botella',
    'paquete',
  ];

  /// Unidades de compra admitidas al crear/editar un insumo.
  static const List<String> buyUnits = [
    'lb',
    'oz',
    'g',
    'kg',
    'L',
    'ml',
    'u',
    'botella',
    'paquete',
  ];

  /// Factor multiplicador para convertir [recipeUnit] a [buyUnit].
  ///
  /// `cantidad_receta * factor = cantidad_en_unidad_de_compra`.
  /// Si el par no se conoce, devuelve `1.0` (mismo valor numérico).
  static double toBuyUnitFactor({
    required String recipeUnit,
    required String buyUnit,
  }) {
    final recipe = recipeUnit.trim();
    final buy = buyUnit.trim();
    if (recipe == buy) return 1.0;

    return switch (buy) {
      'lb' => switch (recipe) {
        'taza' => 1.0 / 3.5,
        'cda' => 1.0 / 56.0,
        'oz' => 1.0 / 16.0,
        'g' => 1.0 / 454.0,
        'kg' => 2.2046,
        _ => 1.0,
      },
      'oz' => switch (recipe) {
        'lb' => 16.0,
        'g' => 1.0 / 28.35,
        'kg' => 35.274,
        'taza' => 16.0 / 3.5,
        'cda' => 16.0 / 56.0,
        _ => 1.0,
      },
      'kg' => switch (recipe) {
        'lb' => 0.4536,
        'oz' => 0.02835,
        'g' => 0.001,
        'taza' => 0.13,
        'cda' => 0.008,
        _ => 1.0,
      },
      'g' => switch (recipe) {
        'lb' => 454.0,
        'oz' => 28.35,
        'kg' => 1000.0,
        'taza' => 454.0 / 3.5,
        'cda' => 454.0 / 56.0,
        _ => 1.0,
      },
      'L' => switch (recipe) {
        'taza' => 0.24,
        'cda' => 0.015,
        'ml' => 0.001,
        'botella' => 0.75,
        _ => 1.0,
      },
      'ml' => switch (recipe) {
        'L' => 1000.0,
        'taza' => 240.0,
        'cda' => 15.0,
        'botella' => 750.0,
        _ => 1.0,
      },
      'botella' => switch (recipe) {
        'cda' => 1.0 / 50.0,
        'taza' => 1.0 / 3.0,
        'ml' => 1.0 / 750.0,
        'L' => 1.0 / 0.75,
        _ => 1.0,
      },
      _ => 1.0,
    };
  }

  /// Calcula el costo en CUP de una línea de receta al precio actual del insumo.
  ///
  /// Preferir [SupplyCostMath.lineCostCup] cuando haya equivalencias del insumo.
  static int lineCostCup({
    required double quantity,
    required String recipeUnit,
    required String buyUnit,
    required int buyUnitPriceCup,
  }) {
    final factor = toBuyUnitFactor(recipeUnit: recipeUnit, buyUnit: buyUnit);
    return (quantity * factor * buyUnitPriceCup).round();
  }
}
