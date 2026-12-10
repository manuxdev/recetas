import 'package:recetas/domain/model/catalog/models.dart';

/// DTO de producto e inventario en casa.
class ProductDto {
  const ProductDto({
    required this.id,
    required this.name,
    this.photoKey,
    required this.unitName,
    required this.shelfLifeDays,
    required this.defaultPriceCup,
  });

  factory ProductDto.fromMap(Map<String, Object?> map) {
    return ProductDto(
      id: map['id']! as String,
      name: map['name']! as String,
      photoKey: map['photo_key'] as String?,
      unitName: map['unit_name']! as String,
      shelfLifeDays: (map['shelf_life_days']! as num).toInt(),
      defaultPriceCup: (map['default_price_cup']! as num).toInt(),
    );
  }

  final String id;
  final String name;
  final String? photoKey;
  final String unitName;
  final int shelfLifeDays;
  final int defaultPriceCup;

  Product toDomain() {
    return Product(
      id: id,
      name: name,
      photoKey: photoKey,
      unitName: unitName,
      shelfLifeDays: shelfLifeDays,
      defaultPriceCup: defaultPriceCup,
    );
  }
}

class ProductWithStockDto {
  const ProductWithStockDto({
    required this.product,
    required this.availableAtHome,
  });

  final ProductDto product;
  final int availableAtHome;

  ProductWithStock toDomain() {
    return ProductWithStock(
      product: product.toDomain(),
      availableAtHome: availableAtHome < 0 ? 0 : availableAtHome,
    );
  }
}
