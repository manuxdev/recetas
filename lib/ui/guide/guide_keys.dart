import 'package:flutter/widgets.dart';

/// GlobalKeys precisos (controles concretos, no pantallas enteras).
abstract final class GuideKeys {
  // —— Inicio ——
  static final GlobalKey homeProfit = GlobalKey(debugLabel: 'g_home_profit');
  static final GlobalKey homePocket = GlobalKey(debugLabel: 'g_home_pocket');
  static final GlobalKey homeOnStreet = GlobalKey(debugLabel: 'g_home_street');
  static final GlobalKey homeToCollect = GlobalKey(
    debugLabel: 'g_home_collect',
  );
  static final GlobalKey homeQuickActions = GlobalKey(
    debugLabel: 'g_home_actions',
  );
  static final GlobalKey homeAlerts = GlobalKey(debugLabel: 'g_home_alerts');
  static final GlobalKey homeSettings = GlobalKey(
    debugLabel: 'g_home_settings',
  );

  static List<GlobalKey> get homeTour => [
    homeProfit,
    homePocket,
    homeOnStreet,
    homeToCollect,
    homeQuickActions,
    homeAlerts,
    homeSettings,
  ];

  // —— Tandas (tab) ——
  static final GlobalKey bakeHeader = GlobalKey(debugLabel: 'g_bake_header');
  static final GlobalKey bakeFirstBatch = GlobalKey(debugLabel: 'g_bake_first');
  static final GlobalKey bakeFab = GlobalKey(debugLabel: 'g_bake_fab');

  static List<GlobalKey> get bakeTabTour => [
    bakeHeader,
    bakeFirstBatch,
    bakeFab,
  ];

  // —— S21 Selección ——
  static final GlobalKey bakeSelectProducts = GlobalKey(
    debugLabel: 'g_bake_sel_prod',
  );
  static final GlobalKey bakeSelectVersion = GlobalKey(
    debugLabel: 'g_bake_sel_ver',
  );
  static final GlobalKey bakeSelectContinue = GlobalKey(
    debugLabel: 'g_bake_sel_go',
  );

  static List<GlobalKey> get bakeSelectTour => [
    bakeSelectProducts,
    bakeSelectVersion,
    bakeSelectContinue,
  ];

  // —— S22 Ingredientes ——
  static final GlobalKey bakeIngScale = GlobalKey(
    debugLabel: 'g_bake_ing_scale',
  );
  static final GlobalKey bakeIngLine = GlobalKey(debugLabel: 'g_bake_ing_line');
  static final GlobalKey bakeIngCost = GlobalKey(debugLabel: 'g_bake_ing_cost');
  static final GlobalKey bakeIngContinue = GlobalKey(
    debugLabel: 'g_bake_ing_go',
  );

  static List<GlobalKey> get bakeIngredientsTour => [
    bakeIngScale,
    bakeIngLine,
    bakeIngCost,
    bakeIngContinue,
  ];

  // —— S23 Horno ——
  static final GlobalKey bakeOvenYield = GlobalKey(
    debugLabel: 'g_bake_ov_yield',
  );
  static final GlobalKey bakeOvenStages = GlobalKey(
    debugLabel: 'g_bake_ov_stages',
  );
  static final GlobalKey bakeOvenExtras = GlobalKey(
    debugLabel: 'g_bake_ov_extras',
  );
  static final GlobalKey bakeOvenStart = GlobalKey(
    debugLabel: 'g_bake_ov_start',
  );

  static List<GlobalKey> get bakeOvenTour => [
    bakeOvenYield,
    bakeOvenStages,
    bakeOvenExtras,
    bakeOvenStart,
  ];

  // —— Ventas tab ——
  static final GlobalKey salesTotals = GlobalKey(debugLabel: 'g_sales_totals');
  static final GlobalKey salesActions = GlobalKey(
    debugLabel: 'g_sales_actions',
  );
  static final GlobalKey salesPlaces = GlobalKey(debugLabel: 'g_sales_places');
  static final GlobalKey salesFab = GlobalKey(debugLabel: 'g_sales_fab');

  static List<GlobalKey> get salesTabTour => [
    salesTotals,
    salesActions,
    salesPlaces,
    salesFab,
  ];

  // —— S31 Vender ——
  static final GlobalKey quickSaleProduct = GlobalKey(debugLabel: 'g_qs_prod');
  static final GlobalKey quickSaleQty = GlobalKey(debugLabel: 'g_qs_qty');
  static final GlobalKey quickSalePay = GlobalKey(debugLabel: 'g_qs_pay');

  static List<GlobalKey> get quickSaleTour => [
    quickSaleProduct,
    quickSaleQty,
    quickSalePay,
  ];

  // —— S63 Llevar ——
  static final GlobalKey deliverPlace = GlobalKey(debugLabel: 'g_del_place');
  static final GlobalKey deliverProducts = GlobalKey(debugLabel: 'g_del_prod');
  static final GlobalKey deliverConfirm = GlobalKey(debugLabel: 'g_del_go');

  static List<GlobalKey> get deliverTour => [
    deliverPlace,
    deliverProducts,
    deliverConfirm,
  ];

  // —— Recetas tab ——
  static final GlobalKey recipesPriceBtn = GlobalKey(debugLabel: 'g_rec_price');
  static final GlobalKey recipesFirstCard = GlobalKey(debugLabel: 'g_rec_card');
  static final GlobalKey recipesFab = GlobalKey(debugLabel: 'g_rec_fab');

  static List<GlobalKey> get recipesTabTour => [
    recipesPriceBtn,
    recipesFirstCard,
    recipesFab,
  ];

  // —— S41 Producto ——
  static final GlobalKey productVersions = GlobalKey(debugLabel: 'g_prod_ver');
  static final GlobalKey productBakeCta = GlobalKey(debugLabel: 'g_prod_bake');

  static List<GlobalKey> get productDetailTour => [
    productVersions,
    productBakeCta,
  ];

  // —— Insumos tab ——
  static final GlobalKey suppliesMode = GlobalKey(debugLabel: 'g_sup_mode');
  static final GlobalKey suppliesFirstRow = GlobalKey(debugLabel: 'g_sup_row');
  static final GlobalKey suppliesFab = GlobalKey(debugLabel: 'g_sup_fab');

  static List<GlobalKey> get suppliesTabTour => [
    suppliesMode,
    suppliesFirstRow,
    suppliesFab,
  ];

  // —— S53 Compré ——
  static final GlobalKey purchaseQty = GlobalKey(debugLabel: 'g_pur_qty');
  static final GlobalKey purchaseTotal = GlobalKey(debugLabel: 'g_pur_total');
  static final GlobalKey purchaseSave = GlobalKey(debugLabel: 'g_pur_save');

  static List<GlobalKey> get quickPurchaseTour => [
    purchaseQty,
    purchaseTotal,
    purchaseSave,
  ];

  // —— S60 Lugares ——
  static final GlobalKey placesFirstCard = GlobalKey(debugLabel: 'g_plc_card');
  static final GlobalKey placesFab = GlobalKey(debugLabel: 'g_plc_fab');

  static List<GlobalKey> get placesListTour => [placesFirstCard, placesFab];

  // —— S62 Detalle lugar ——
  static final GlobalKey placeDetailStock = GlobalKey(
    debugLabel: 'g_pld_stock',
  );
  static final GlobalKey placeDetailActions = GlobalKey(
    debugLabel: 'g_pld_act',
  );

  static List<GlobalKey> get placeDetailTour => [
    placeDetailStock,
    placeDetailActions,
  ];
}
