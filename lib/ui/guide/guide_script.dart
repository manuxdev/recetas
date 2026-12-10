import 'package:flutter/widgets.dart';
import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/guide/guide_catalog.dart';
import 'package:recetas/ui/guide/guide_keys.dart';
import 'package:recetas/ui/guide/guide_shell_bridge.dart';
import 'package:stacked_services/stacked_services.dart';

/// IDs estables del sample para navegar pantallas internas.
abstract final class GuideSampleIds {
  static const productPolvorones = 'prod_polvorones';
  static const versionPolV3 = 'ver_pol_v3';
  static const supplyFlour = 'sup_flour';
  static const placeEsquina = 'sp_esquina';
}

/// Contexto de navegación para preparar un segmento.
class GuideNavContext {
  const GuideNavContext({
    required this.navigation,
    required this.shell,
    required this.catalog,
  });

  final NavigationService navigation;
  final GuideShellBridge shell;
  final CatalogRepository catalog;

  Future<void> goShellTab(int index) async {
    navigation.popUntil((route) {
      return route.settings.name == Routes.shellView || route.isFirst;
    });
    shell.requestTab(index);
  }

  Future<NewBatchDraft?> buildSampleBakeDraft() async {
    final detail = await catalog.getVersionDetail(GuideSampleIds.versionPolV3);
    if (detail == null) return null;
    // Misma conversión que bake-select: sin buyUnit/factor el costo se infla.
    return buildBatchDraftFromDetail(detail).copyWith(
      extraCosts: const [
        BatchExtraCost(id: 'gas', label: 'Gas', amountCup: 150),
        BatchExtraCost(id: 'bags', label: 'Bolsas', amountCup: 60),
      ],
    );
  }
}

/// Un tramo = una pantalla con sus targets.
class GuideSegment {
  const GuideSegment({required this.id, required this.keys, this.prepare});

  final String id;
  final List<GlobalKey> keys;
  final Future<void> Function(GuideNavContext ctx)? prepare;
}

/// Guiones por flujo (pantalla a pantalla).
abstract final class GuideScript {
  static List<GuideSegment> segmentsFor(GuideFlow flow) => switch (flow) {
    GuideFlow.home => _home,
    GuideFlow.bake => _bake,
    GuideFlow.sales => _sales,
    GuideFlow.recipes => _recipes,
    GuideFlow.supplies => _supplies,
    GuideFlow.places => _places,
  };

  static final _home = [
    GuideSegment(id: 'home', keys: GuideKeys.homeTour, prepare: _prepHome),
  ];

  static final _bake = [
    GuideSegment(
      id: 'bake_tab',
      keys: GuideKeys.bakeTabTour,
      prepare: _prepBakeTab,
    ),
    GuideSegment(
      id: 'bake_select',
      keys: GuideKeys.bakeSelectTour,
      prepare: _prepBakeSelect,
    ),
    GuideSegment(
      id: 'bake_ingredients',
      keys: GuideKeys.bakeIngredientsTour,
      prepare: _prepBakeIngredients,
    ),
    GuideSegment(
      id: 'bake_oven',
      keys: GuideKeys.bakeOvenTour,
      prepare: _prepBakeOven,
    ),
  ];

  static final _sales = [
    GuideSegment(
      id: 'sales_tab',
      keys: GuideKeys.salesTabTour,
      prepare: _prepSalesTab,
    ),
    GuideSegment(
      id: 'quick_sale',
      keys: GuideKeys.quickSaleTour,
      prepare: _prepQuickSale,
    ),
    GuideSegment(
      id: 'deliver',
      keys: GuideKeys.deliverTour,
      prepare: _prepDeliver,
    ),
  ];

  static final _recipes = [
    GuideSegment(
      id: 'recipes_tab',
      keys: GuideKeys.recipesTabTour,
      prepare: _prepRecipesTab,
    ),
    GuideSegment(
      id: 'product_detail',
      keys: GuideKeys.productDetailTour,
      prepare: _prepProductDetail,
    ),
  ];

  static final _supplies = [
    GuideSegment(
      id: 'supplies_tab',
      keys: GuideKeys.suppliesTabTour,
      prepare: _prepSuppliesTab,
    ),
    GuideSegment(
      id: 'quick_purchase',
      keys: GuideKeys.quickPurchaseTour,
      prepare: _prepQuickPurchase,
    ),
  ];

  static final _places = [
    GuideSegment(
      id: 'places_list',
      keys: GuideKeys.placesListTour,
      prepare: _prepPlacesList,
    ),
    GuideSegment(
      id: 'place_detail',
      keys: GuideKeys.placeDetailTour,
      prepare: _prepPlaceDetail,
    ),
    GuideSegment(
      id: 'deliver',
      keys: GuideKeys.deliverTour,
      prepare: _prepDeliver,
    ),
  ];

  static Future<void> _prepHome(GuideNavContext ctx) => ctx.goShellTab(0);

  static Future<void> _prepBakeTab(GuideNavContext ctx) => ctx.goShellTab(1);

  static Future<void> _prepBakeSelect(GuideNavContext ctx) async {
    await ctx.goShellTab(1);
    await ctx.navigation.navigateToBakeSelectView();
  }

  static Future<void> _prepBakeIngredients(GuideNavContext ctx) async {
    final draft = await ctx.buildSampleBakeDraft();
    if (draft == null) return;
    await ctx.goShellTab(1);
    await ctx.navigation.navigateToBakeIngredientsView(draft: draft);
  }

  static Future<void> _prepBakeOven(GuideNavContext ctx) async {
    final draft = await ctx.buildSampleBakeDraft();
    if (draft == null) return;
    await ctx.goShellTab(1);
    await ctx.navigation.navigateToBakeOvenView(draft: draft);
  }

  static Future<void> _prepSalesTab(GuideNavContext ctx) => ctx.goShellTab(2);

  static Future<void> _prepQuickSale(GuideNavContext ctx) async {
    await ctx.goShellTab(2);
    await ctx.navigation.navigateToQuickSaleView();
  }

  static Future<void> _prepDeliver(GuideNavContext ctx) async {
    await ctx.goShellTab(2);
    await ctx.navigation.navigateToDeliverView();
  }

  static Future<void> _prepRecipesTab(GuideNavContext ctx) => ctx.goShellTab(3);

  static Future<void> _prepProductDetail(GuideNavContext ctx) async {
    await ctx.goShellTab(3);
    await ctx.navigation.navigateToProductDetailView(
      productId: GuideSampleIds.productPolvorones,
    );
  }

  static Future<void> _prepSuppliesTab(GuideNavContext ctx) =>
      ctx.goShellTab(4);

  static Future<void> _prepQuickPurchase(GuideNavContext ctx) async {
    await ctx.goShellTab(4);
    await ctx.navigation.navigateToQuickPurchaseView(
      initialSupplyId: GuideSampleIds.supplyFlour,
    );
  }

  static Future<void> _prepPlacesList(GuideNavContext ctx) async {
    await ctx.goShellTab(2);
    await ctx.navigation.navigateToPlacesView();
  }

  static Future<void> _prepPlaceDetail(GuideNavContext ctx) async {
    await ctx.goShellTab(2);
    await ctx.navigation.navigateToPlaceDetailView(
      sellingPointId: GuideSampleIds.placeEsquina,
    );
  }
}
