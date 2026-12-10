/// Producto vendible de la panadería (Polvorones, Panqué, Pan, etc.).
class Product {
  const Product({
    required this.id,
    required this.name,
    this.photoKey,
    required this.unitName,
    required this.shelfLifeDays,
    required this.defaultPriceCup,
  });

  final String id;
  final String name;
  final String? photoKey;
  final String unitName;
  final int shelfLifeDays;
  final int defaultPriceCup;
}

/// Producto acompañado de su inventario disponible en casa.
class ProductWithStock {
  const ProductWithStock({
    required this.product,
    required this.availableAtHome,
  });

  final Product product;
  final int availableAtHome;
}
