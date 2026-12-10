import 'dart:convert';

import 'package:recetas/data/datasource/local/local_database_datasource.dart';
import 'package:sqflite/sqflite.dart';

/// Carga datos de muestra realistas en SQLite para probar la aplicación
/// desde el primer día (productos, recetas, tandas, ventas, entregas y compras).
abstract final class SampleDataSeeder {
  static Future<void> seed(LocalDatabaseDt database) async {
    await database.clearAllData();

    final now = DateTime.now();
    int ago({int days = 0, int hours = 0, int minutes = 0}) => now
        .subtract(Duration(days: days, hours: hours, minutes: minutes))
        .millisecondsSinceEpoch;

    await database.transaction((txn) async {
      // Tasa de cambio USD e historial reciente para S03
      final rates = [
        ('rate_4', 950, ago(days: 24)),
        ('rate_3', 945, ago(days: 17)),
        ('rate_2', 960, ago(days: 9)),
        ('rate_1', 980, ago(days: 2)),
      ];
      for (final rate in rates) {
        await txn.insert('exchange_rates', {
          'id': rate.$1,
          'rate_cup_per_usd': rate.$2,
          'recorded_at': rate.$3,
        });
      }

      // Insumos (con stock actual y nivel mínimo para el módulo de Almacén)
      final supplies = [
        {
          'id': 'sup_flour',
          'name': 'Harina',
          'buy_unit': 'lb',
          'last_price_cup': 550,
          'previous_price_cup': 500,
          'last_purchased_at': ago(days: 2),
          'stock_quantity': 4.5,
          'min_stock': 4.0,
        },
        {
          'id': 'sup_butter',
          'name': 'Manteca',
          'buy_unit': 'L',
          'last_price_cup': 2800,
          'previous_price_cup': 2950,
          'last_purchased_at': ago(days: 3),
          'stock_quantity': 0.4,
          'min_stock': 1.0,
        },
        {
          'id': 'sup_sugar',
          'name': 'Azúcar',
          'buy_unit': 'lb',
          'last_price_cup': 480,
          'previous_price_cup': 480,
          'last_purchased_at': ago(days: 10),
          'stock_quantity': 5.0,
          'min_stock': 2.0,
        },
        {
          'id': 'sup_eggs',
          'name': 'Huevos',
          'buy_unit': 'u',
          'last_price_cup': 90,
          'previous_price_cup': 80,
          'last_purchased_at': ago(days: 4),
          'stock_quantity': 12.0,
          'min_stock': 15.0,
        },
        {
          'id': 'sup_vanilla',
          'name': 'Vainilla',
          'buy_unit': 'botella',
          'last_price_cup': 600,
          'previous_price_cup': 600,
          'last_purchased_at': ago(days: 14),
          'stock_quantity': 1.0,
          'min_stock': 0.5,
        },
      ];
      for (final row in supplies) {
        await txn.insert('supplies', row);
      }

      // Compras de insumos (esta semana supera ingresos en efectivo -> Bolsillo negativo en Semana, positivo en Mes)
      // Se añaden compras de hace >30 días para historial de S51 sin alterar el período mensual.
      final purchases = [
        {
          'id': 'pur_1_h3',
          'supply_id': 'sup_flour',
          'quantity': 5.0,
          'unit': 'lb',
          'total_paid_cup': 2250,
          'unit_price_cup': 450,
          'purchased_at': ago(days: 55),
        },
        {
          'id': 'pur_1_h2',
          'supply_id': 'sup_flour',
          'quantity': 5.0,
          'unit': 'lb',
          'total_paid_cup': 2400,
          'unit_price_cup': 480,
          'purchased_at': ago(days: 42),
        },
        {
          'id': 'pur_1_h1',
          'supply_id': 'sup_flour',
          'quantity': 6.0,
          'unit': 'lb',
          'total_paid_cup': 3000,
          'unit_price_cup': 500,
          'purchased_at': ago(days: 34),
        },
        {
          'id': 'pur_1',
          'supply_id': 'sup_flour',
          'quantity': 6.0,
          'unit': 'lb',
          'total_paid_cup': 3300,
          'unit_price_cup': 550,
          'purchased_at': ago(days: 2),
        },
        {
          'id': 'pur_2',
          'supply_id': 'sup_butter',
          'quantity': 1.0,
          'unit': 'L',
          'total_paid_cup': 2800,
          'unit_price_cup': 2800,
          'purchased_at': ago(days: 3),
        },
        {
          'id': 'pur_3',
          'supply_id': 'sup_eggs',
          'quantity': 20.0,
          'unit': 'u',
          'total_paid_cup': 1800,
          'unit_price_cup': 90,
          'purchased_at': ago(days: 12),
        },
        {
          'id': 'pur_4',
          'supply_id': 'sup_sugar',
          'quantity': 4.0,
          'unit': 'lb',
          'total_paid_cup': 1920,
          'unit_price_cup': 480,
          'purchased_at': ago(days: 15),
        },
      ];
      for (final row in purchases) {
        await txn.insert('supply_purchases', row);
      }

      // Movimientos iniciales del almacén coherentes con compras y últimas tandas
      final seedMovements = [
        {
          'id': 'sm_flour_pur',
          'supply_id': 'sup_flour',
          'kind': 'purchase',
          'delta_qty': 6.0,
          'resulting_stock': 6.5,
          'cost_impact_cup': 0,
          'purchase_id': 'pur_1',
          'note': 'Compra registrada',
          'created_at': ago(days: 2),
        },
        {
          'id': 'sm_flour_use',
          'supply_id': 'sup_flour',
          'kind': 'batch_use',
          'delta_qty': -2.0,
          'resulting_stock': 4.5,
          'cost_impact_cup': 0,
          'batch_id': 'batch_pol_12',
          'note': 'Polvorones · T12',
          'created_at': ago(days: 1, hours: 18),
        },
        {
          'id': 'sm_butter_pur',
          'supply_id': 'sup_butter',
          'kind': 'purchase',
          'delta_qty': 1.0,
          'resulting_stock': 1.1,
          'cost_impact_cup': 0,
          'purchase_id': 'pur_2',
          'note': 'Compra registrada',
          'created_at': ago(days: 3),
        },
        {
          'id': 'sm_butter_use',
          'supply_id': 'sup_butter',
          'kind': 'batch_use',
          'delta_qty': -0.5,
          'resulting_stock': 0.6,
          'cost_impact_cup': 0,
          'batch_id': 'batch_pol_12',
          'note': 'Polvorones · T12',
          'created_at': ago(days: 1, hours: 18),
        },
        {
          'id': 'sm_butter_panq',
          'supply_id': 'sup_butter',
          'kind': 'batch_use',
          'delta_qty': -0.2,
          'resulting_stock': 0.4,
          'cost_impact_cup': 0,
          'batch_id': 'batch_panq_6',
          'note': 'Panqué · T6',
          'created_at': ago(days: 1, hours: 6),
        },
        {
          'id': 'sm_eggs_use',
          'supply_id': 'sup_eggs',
          'kind': 'batch_use',
          'delta_qty': -4.0,
          'resulting_stock': 12.0,
          'cost_impact_cup': 0,
          'batch_id': 'batch_pol_12',
          'note': 'Polvorones · T12',
          'created_at': ago(days: 1, hours: 18),
        },
        {
          'id': 'sm_sugar_use',
          'supply_id': 'sup_sugar',
          'kind': 'batch_use',
          'delta_qty': -1.25,
          'resulting_stock': 5.0,
          'cost_impact_cup': 0,
          'batch_id': 'batch_pol_12',
          'note': 'Polvorones · T12',
          'created_at': ago(days: 1, hours: 18),
        },
      ];
      for (final mv in seedMovements) {
        await txn.insert('supply_movements', mv);
      }

      // Equivalencias de rendimiento en receta por insumo
      final conversions = [
        ('sc_flour_cup', 'sup_flour', 'taza', 3.5),
        ('sc_flour_g', 'sup_flour', 'g', 454.0),
        ('sc_sugar_cup', 'sup_sugar', 'taza', 2.25),
        ('sc_butter_cup', 'sup_butter', 'taza', 4.2),
      ];
      for (final conv in conversions) {
        await txn.insert('supply_conversions', {
          'id': conv.$1,
          'supply_id': conv.$2,
          'recipe_unit': conv.$3,
          'units_per_buy_unit': conv.$4,
        });
      }

      // Productos
      final products = [
        {
          'id': 'prod_polvorones',
          'name': 'Polvorones',
          'photo_key': 'polvorones',
          'unit_name': 'polvorón',
          'shelf_life_days': 7,
          'default_price_cup': 100,
          'sort_order': 0,
        },
        {
          'id': 'prod_panque',
          'name': 'Panqué',
          'photo_key': 'panque',
          'unit_name': 'unidad',
          'shelf_life_days': 5,
          'default_price_cup': 180,
          'sort_order': 1,
        },
        {
          'id': 'prod_pan',
          'name': 'Pan',
          'photo_key': 'pan',
          'unit_name': 'unidad',
          'shelf_life_days': 3,
          'default_price_cup': 60,
          'sort_order': 2,
        },
      ];
      for (final row in products) {
        await txn.insert('products', row);
      }

      // Versiones de receta
      final versions = [
        {
          'id': 'ver_pol_v3',
          'product_id': 'prod_polvorones',
          'code': 'v3',
          'title': 'Más manteca',
          'expected_yield': 100,
          'is_best': 1,
          'created_at': ago(days: 25),
        },
        {
          'id': 'ver_pol_v2',
          'product_id': 'prod_polvorones',
          'code': 'v2',
          'title': 'Menos harina',
          'expected_yield': 95,
          'is_best': 0,
          'created_at': ago(days: 40),
        },
        {
          'id': 'ver_pol_v1',
          'product_id': 'prod_polvorones',
          'code': 'v1',
          'title': 'De la abuela',
          'expected_yield': 90,
          'is_best': 0,
          'created_at': ago(days: 60),
        },
        {
          'id': 'ver_panq_v2',
          'product_id': 'prod_panque',
          'code': 'v2',
          'title': 'Con naranja',
          'expected_yield': 12,
          'is_best': 1,
          'created_at': ago(days: 18),
        },
        {
          'id': 'ver_panq_v1',
          'product_id': 'prod_panque',
          'code': 'v1',
          'title': 'Clásico',
          'expected_yield': 12,
          'is_best': 0,
          'created_at': ago(days: 45),
        },
        {
          'id': 'ver_pan_v1',
          'product_id': 'prod_pan',
          'code': 'v1',
          'title': 'Pan suave',
          'expected_yield': 20,
          'is_best': 1,
          'created_at': ago(days: 30),
        },
      ];
      for (final row in versions) {
        await txn.insert('recipe_versions', row);
      }

      // Ingredientes por versión
      final recipeIngredients = [
        // Polvorones v3 (3.610 CUP de ingredientes)
        ('ri_1', 'ver_pol_v3', 'sup_flour', 2.0, 'lb', 0),
        ('ri_2', 'ver_pol_v3', 'sup_butter', 0.5, 'L', 1),
        ('ri_3', 'ver_pol_v3', 'sup_sugar', 1.25, 'lb', 2),
        ('ri_4', 'ver_pol_v3', 'sup_eggs', 4.0, 'u', 3),
        ('ri_5', 'ver_pol_v3', 'sup_vanilla', 0.25, 'botella', 4),
        // Polvorones v2
        ('ri_6', 'ver_pol_v2', 'sup_flour', 2.2, 'lb', 0),
        ('ri_7', 'ver_pol_v2', 'sup_butter', 0.45, 'L', 1),
        ('ri_8', 'ver_pol_v2', 'sup_sugar', 1.0, 'lb', 2),
        ('ri_9', 'ver_pol_v2', 'sup_eggs', 4.0, 'u', 3),
        // Polvorones v1
        ('ri_10', 'ver_pol_v1', 'sup_flour', 2.4, 'lb', 0),
        ('ri_11', 'ver_pol_v1', 'sup_butter', 0.4, 'L', 1),
        ('ri_12', 'ver_pol_v1', 'sup_sugar', 1.0, 'lb', 2),
        // Panqué v2 (~172 c/u con gas)
        ('ri_13', 'ver_panq_v2', 'sup_flour', 1.2, 'lb', 0),
        ('ri_14', 'ver_panq_v2', 'sup_butter', 0.2, 'L', 1),
        ('ri_15', 'ver_panq_v2', 'sup_sugar', 0.5, 'lb', 2),
        ('ri_16', 'ver_panq_v2', 'sup_eggs', 5.0, 'u', 3),
        // Panqué v1
        ('ri_17', 'ver_panq_v1', 'sup_flour', 1.3, 'lb', 0),
        ('ri_18', 'ver_panq_v1', 'sup_butter', 0.18, 'L', 1),
        ('ri_19', 'ver_panq_v1', 'sup_sugar', 0.5, 'lb', 2),
        ('ri_20', 'ver_panq_v1', 'sup_eggs', 4.0, 'u', 3),
        // Pan v1
        ('ri_21', 'ver_pan_v1', 'sup_flour', 0.6, 'lb', 0),
        ('ri_22', 'ver_pan_v1', 'sup_butter', 0.05, 'L', 1),
        ('ri_23', 'ver_pan_v1', 'sup_sugar', 0.1, 'lb', 2),
        ('ri_24', 'ver_pan_v1', 'sup_eggs', 1.0, 'u', 3),
      ];
      for (final item in recipeIngredients) {
        await txn.insert('recipe_ingredients', {
          'id': item.$1,
          'version_id': item.$2,
          'supply_id': item.$3,
          'quantity': item.$4,
          'unit': item.$5,
          'sort_order': item.$6,
        });
      }

      // Etapas de horno
      final stages = [
        ('rs_1', 'ver_pol_v3', 0, 'Hornear', '180° · bandeja del medio', 12),
        ('rs_2', 'ver_pol_v3', 1, 'Dorar', '200° · arriba', 3),
        ('rs_3', 'ver_pol_v2', 0, 'Hornear', '180° · bandeja del medio', 13),
        ('rs_4', 'ver_pol_v1', 0, 'Hornear', '180° · bandeja del medio', 14),
        ('rs_5', 'ver_panq_v2', 0, 'Hornear', '175° · molde engrasado', 25),
        ('rs_6', 'ver_panq_v2', 1, 'Dorar', '195° · arriba', 5),
        ('rs_7', 'ver_panq_v1', 0, 'Hornear', '175° · molde engrasado', 28),
        ('rs_8', 'ver_pan_v1', 0, 'Hornear', '190° · bandeja baja', 18),
      ];
      for (final st in stages) {
        await txn.insert('recipe_stages', {
          'id': st.$1,
          'version_id': st.$2,
          'stage_index': st.$3,
          'name': st.$4,
          'temperature_note': st.$5,
          'minutes': st.$6,
        });
      }

      // Tandas históricas y de esta semana
      await _insertCompletedBatch(
        txn,
        id: 'batch_pol_12',
        productId: 'prod_polvorones',
        versionId: 'ver_pol_v3',
        batchNumber: 12,
        expectedUnits: 100,
        startedAt: ago(days: 1, hours: 3),
        completedAt: ago(days: 1, hours: 2),
        ingredientsCost: 3450,
        extrasCost: 210,
        goodUnits: 96,
        defectiveUnits: 4,
        rating: 4,
        likedTags: 'Sabor|Dorado',
        missedTags: 'Azúcar',
        nextChangeNote: 'Un poco más de azúcar: 1,5 lb',
        hasPhoto: true,
      );

      await _insertCompletedBatch(
        txn,
        id: 'batch_pan_9',
        productId: 'prod_pan',
        versionId: 'ver_pan_v1',
        batchNumber: 9,
        expectedUnits: 20,
        startedAt: ago(days: 3, hours: 4),
        completedAt: ago(days: 3, hours: 3),
        ingredientsCost: 540,
        extrasCost: 80,
        goodUnits: 20,
        defectiveUnits: 0,
        rating: 4,
        likedTags: 'Textura|Sabor',
        missedTags: '',
        hasPhoto: false,
      );

      await _insertCompletedBatch(
        txn,
        id: 'batch_panq_6',
        productId: 'prod_panque',
        versionId: 'ver_panq_v2',
        batchNumber: 6,
        expectedUnits: 12,
        startedAt: ago(days: 4, hours: 5),
        completedAt: ago(days: 4, hours: 4),
        ingredientsCost: 1910,
        extrasCost: 154,
        goodUnits: 12,
        defectiveUnits: 0,
        rating: 4,
        likedTags: 'Sabor',
        missedTags: 'Tiempo',
        nextChangeNote: 'Dejar 3 min más de dorado',
        hasPhoto: false,
      );

      // Tandas del mes (hace 12–16 días)
      await _insertCompletedBatch(
        txn,
        id: 'batch_pol_11',
        productId: 'prod_polvorones',
        versionId: 'ver_pol_v3',
        batchNumber: 11,
        expectedUnits: 100,
        startedAt: ago(days: 12),
        completedAt: ago(days: 12) + 3600000,
        ingredientsCost: 3400,
        extrasCost: 200,
        goodUnits: 98,
        defectiveUnits: 2,
        rating: 5,
        likedTags: 'Textura|Sabor|Dorado',
        missedTags: '',
        hasPhoto: true,
      );

      await _insertCompletedBatch(
        txn,
        id: 'batch_pol_10',
        productId: 'prod_polvorones',
        versionId: 'ver_pol_v2',
        batchNumber: 10,
        expectedUnits: 95,
        startedAt: ago(days: 16),
        completedAt: ago(days: 16) + 3600000,
        ingredientsCost: 3500,
        extrasCost: 205,
        goodUnits: 92,
        defectiveUnits: 3,
        rating: 4,
        likedTags: 'Dorado',
        missedTags: '',
        hasPhoto: false,
      );

      // Tanda 7 de Panqué pendiente de control de calidad (S20 + aviso S10)
      await txn.insert('batches', {
        'id': 'batch_panq_7',
        'product_id': 'prod_panque',
        'version_id': 'ver_panq_v2',
        'batch_number': 7,
        'multiplier': 1.0,
        'expected_units': 12,
        'status': 'pending_qc',
        'current_stage_index': 1,
        'stage_started_at': ago(minutes: 50),
        'stage_ends_at': ago(minutes: 20),
        'started_at': ago(minutes: 50),
        'finished_baking_at': ago(minutes: 20),
        'completed_at': null,
        'ingredients_cost_cup': 1910,
        'extras_cost_cup': 154,
        'total_cost_cup': 2064,
      });
      await txn.insert('batch_stages', {
        'id': 'bs_panq7_0',
        'batch_id': 'batch_panq_7',
        'stage_index': 0,
        'name': 'Hornear',
        'temperature_note': '175° · molde engrasado',
        'minutes': 25,
      });
      await txn.insert('batch_stages', {
        'id': 'bs_panq7_1',
        'batch_id': 'batch_panq_7',
        'stage_index': 1,
        'name': 'Dorar',
        'temperature_note': '195° · arriba',
        'minutes': 5,
      });

      // Lugares de venta
      await txn.insert('selling_points', {
        'id': 'sp_esquina',
        'name': 'Cafetería La Esquina',
        'icon_key': 'storefront',
        'phone': '+53 5234 8910',
        'pays_on_delivery': 0,
      });
      await txn.insert('selling_points', {
        'id': 'sp_marta',
        'name': 'Bodega de Marta',
        'icon_key': 'storefront',
        'phone': null,
        'pays_on_delivery': 0,
      });
      await txn.insert('selling_points', {
        'id': 'sp_ana',
        'name': 'Vecina Ana',
        'icon_key': 'cottage',
        'phone': null,
        'pays_on_delivery': 0,
      });

      // Precios personalizados por lugar
      final placePrices = [
        ('sp_esquina', 'prod_polvorones', 110),
        ('sp_esquina', 'prod_panque', 190),
        ('sp_esquina', 'prod_pan', 65),
        ('sp_marta', 'prod_panque', 180),
      ];
      for (final pp in placePrices) {
        await txn.insert('selling_point_prices', {
          'selling_point_id': pp.$1,
          'product_id': pp.$2,
          'unit_price_cup': pp.$3,
        });
      }

      // Ventas en casa esta semana
      await txn.insert('sales', {
        'id': 'sale_1',
        'batch_id': 'batch_pol_12',
        'product_id': 'prod_polvorones',
        'units_sold': 25,
        'total_amount_cup': 2500,
        'payment_method': 'cash',
        'sold_at': ago(days: 1, hours: 1),
      });
      await txn.insert('sales', {
        'id': 'sale_2',
        'batch_id': 'batch_pan_9',
        'product_id': 'prod_pan',
        'units_sold': 16,
        'total_amount_cup': 960,
        'payment_method': 'transfer',
        'sold_at': ago(days: 2),
      });
      final startOfToday = DateTime(
        now.year,
        now.month,
        now.day,
      ).millisecondsSinceEpoch;
      final todaySaleAt =
          startOfToday + ((now.millisecondsSinceEpoch - startOfToday) ~/ 2);
      await txn.insert('sales', {
        'id': 'sale_3',
        'batch_id': 'batch_pol_12',
        'product_id': 'prod_polvorones',
        'units_sold': 10,
        'total_amount_cup': 1200,
        'payment_method': 'cash',
        'sold_at': todaySaleAt,
      });

      // Ventas del mes (hace 11–15 días)
      await txn.insert('sales', {
        'id': 'sale_4',
        'batch_id': 'batch_pol_11',
        'product_id': 'prod_polvorones',
        'units_sold': 90,
        'total_amount_cup': 10800,
        'payment_method': 'cash',
        'sold_at': ago(days: 11),
      });
      await txn.insert('sales', {
        'id': 'sale_5',
        'batch_id': 'batch_pol_10',
        'product_id': 'prod_polvorones',
        'units_sold': 80,
        'total_amount_cup': 8800,
        'payment_method': 'transfer',
        'sold_at': ago(days: 14),
      });

      // Entregas en la calle y cobro pendiente
      // 1) Cafetería La Esquina: 20 entregados, 20 vendidos y cobrado parcial -> 1.800 por cobrar
      await txn.insert('deliveries', {
        'id': 'del_esq_1',
        'selling_point_id': 'sp_esquina',
        'batch_id': 'batch_pol_12',
        'product_id': 'prod_polvorones',
        'units_delivered': 20,
        'unit_price_cup': 110,
        'delivered_at': ago(days: 3),
      });
      await txn.insert('settlements', {
        'id': 'set_esq_1',
        'selling_point_id': 'sp_esquina',
        'delivery_id': 'del_esq_1',
        'units_sold': 20,
        'units_lost': 0,
        'units_returned': 0,
        'expected_amount_cup': 2200,
        'received_amount_cup': 400,
        'settled_at': ago(days: 2),
      });

      // 2) Cafetería La Esquina: 20 polvorones actuales en la calle
      await txn.insert('deliveries', {
        'id': 'del_esq_2',
        'selling_point_id': 'sp_esquina',
        'batch_id': 'batch_pol_12',
        'product_id': 'prod_polvorones',
        'units_delivered': 20,
        'unit_price_cup': 110,
        'delivered_at': ago(days: 1),
      });

      // 3) Bodega de Marta: 8 panqués de hace 4 días (alerta de frescura)
      await txn.insert('deliveries', {
        'id': 'del_marta_1',
        'selling_point_id': 'sp_marta',
        'batch_id': 'batch_panq_6',
        'product_id': 'prod_panque',
        'units_delivered': 8,
        'unit_price_cup': 180,
        'delivered_at': ago(days: 4),
      });

      // 4) Vecina Ana: 4 panes en la calle
      await txn.insert('deliveries', {
        'id': 'del_ana_1',
        'selling_point_id': 'sp_ana',
        'batch_id': 'batch_pan_9',
        'product_id': 'prod_pan',
        'units_delivered': 4,
        'unit_price_cup': 60,
        'delivered_at': ago(days: 1),
      });
    });
  }

  static Future<void> _insertCompletedBatch(
    Transaction txn, {
    required String id,
    required String productId,
    required String versionId,
    required int batchNumber,
    required int expectedUnits,
    required int startedAt,
    required int completedAt,
    required int ingredientsCost,
    required int extrasCost,
    required int goodUnits,
    required int defectiveUnits,
    required int rating,
    required String likedTags,
    required String missedTags,
    String? nextChangeNote,
    required bool hasPhoto,
  }) async {
    final totalCost = ingredientsCost + extrasCost;
    await txn.insert('batches', {
      'id': id,
      'product_id': productId,
      'version_id': versionId,
      'batch_number': batchNumber,
      'multiplier': 1.0,
      'expected_units': expectedUnits,
      'status': 'completed',
      'current_stage_index': 0,
      'stage_started_at': startedAt,
      'stage_ends_at': completedAt,
      'started_at': startedAt,
      'finished_baking_at': completedAt,
      'completed_at': completedAt,
      'ingredients_cost_cup': ingredientsCost,
      'extras_cost_cup': extrasCost,
      'total_cost_cup': totalCost,
    });

    await txn.insert('quality_checks', {
      'batch_id': id,
      'good_units': goodUnits,
      'defective_units': defectiveUnits,
      'rating': rating,
      'liked_tags': likedTags,
      'missed_tags': missedTags,
      'next_change_note': nextChangeNote,
      'voice_note_duration_sec': hasPhoto ? 9 : null,
      'voice_bars_json': hasPhoto
          ? jsonEncode([10, 18, 26, 14, 30, 22, 12, 28, 32, 20, 16, 24])
          : null,
      'has_photo': hasPhoto ? 1 : 0,
      'photo_path': null,
      'created_at': completedAt,
    });
  }
}
