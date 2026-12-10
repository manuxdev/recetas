// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// StackedNavigatorGenerator
// **************************************************************************

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:flutter/material.dart' as _i40;
import 'package:flutter/material.dart';
import 'package:recetas/domain/model/batch/models.dart' as _i42;
import 'package:recetas/domain/model/commerce/models.dart' as _i43;
import 'package:recetas/ui/screen/alerts_advice/screens.dart' as _i17;
import 'package:recetas/ui/screen/bake_ingredients/screens.dart' as _i5;
import 'package:recetas/ui/screen/bake_oven/screens.dart' as _i6;
import 'package:recetas/ui/screen/bake_select/screens.dart' as _i4;
import 'package:recetas/ui/screen/batch_detail/screens.dart' as _i34;
import 'package:recetas/ui/screen/batch_events/screens.dart' as _i35;
import 'package:recetas/ui/screen/compare_versions/screens.dart' as _i23;
import 'package:recetas/ui/screen/component_gallery/screens.dart' as _i39;
import 'package:recetas/ui/screen/deliver/screens.dart' as _i11;
import 'package:recetas/ui/screen/guide_hub/screens.dart' as _i15;
import 'package:recetas/ui/screen/loss/screens.dart' as _i38;
import 'package:recetas/ui/screen/mixed_sale/screens.dart' as _i36;
import 'package:recetas/ui/screen/notification_permission/screens.dart' as _i16;
import 'package:recetas/ui/screen/oven_timer/screens.dart' as _i8;
import 'package:recetas/ui/screen/place_detail/screens.dart' as _i32;
import 'package:recetas/ui/screen/place_editor/screens.dart' as _i31;
import 'package:recetas/ui/screen/place_return/screens.dart' as _i33;
import 'package:recetas/ui/screen/places/screens.dart' as _i30;
import 'package:recetas/ui/screen/price_calculator/screens.dart' as _i19;
import 'package:recetas/ui/screen/product_detail/screens.dart' as _i20;
import 'package:recetas/ui/screen/product_editor/screens.dart' as _i24;
import 'package:recetas/ui/screen/quality_check/screens.dart' as _i9;
import 'package:recetas/ui/screen/quick_purchase/screens.dart' as _i13;
import 'package:recetas/ui/screen/quick_sale/screens.dart' as _i10;
import 'package:recetas/ui/screen/recipe_ready/screens.dart' as _i25;
import 'package:recetas/ui/screen/record_batch/screens.dart' as _i7;
import 'package:recetas/ui/screen/reports/screens.dart' as _i18;
import 'package:recetas/ui/screen/sale_detail/screens.dart' as _i37;
import 'package:recetas/ui/screen/settings/screens.dart' as _i14;
import 'package:recetas/ui/screen/settlement/screens.dart' as _i12;
import 'package:recetas/ui/screen/shell/screens.dart' as _i3;
import 'package:recetas/ui/screen/shopping_list/screens.dart' as _i28;
import 'package:recetas/ui/screen/stock_count/screens.dart' as _i29;
import 'package:recetas/ui/screen/supply_detail/screens.dart' as _i26;
import 'package:recetas/ui/screen/supply_editor/screens.dart' as _i27;
import 'package:recetas/ui/screen/version_detail/screens.dart' as _i21;
import 'package:recetas/ui/screen/version_editor/screens.dart' as _i22;
import 'package:recetas/ui/screen/welcome/screens.dart' as _i2;
import 'package:recetas/ui/theme/theme.dart' as _i41;
import 'package:stacked/stacked.dart' as _i1;
import 'package:stacked_services/stacked_services.dart' as _i44;

class Routes {
  static const welcomeView = '/';

  static const shellView = '/shell-view';

  static const bakeSelectView = '/bake-select-view';

  static const bakeIngredientsView = '/bake-ingredients-view';

  static const bakeOvenView = '/bake-oven-view';

  static const recordBatchView = '/record-batch-view';

  static const ovenTimerView = '/oven-timer-view';

  static const qualityCheckView = '/quality-check-view';

  static const quickSaleView = '/quick-sale-view';

  static const deliverView = '/deliver-view';

  static const settlementView = '/settlement-view';

  static const quickPurchaseView = '/quick-purchase-view';

  static const settingsView = '/settings-view';

  static const guideHubView = '/guide-hub-view';

  static const notificationPermissionView = '/notification-permission-view';

  static const alertsAdviceView = '/alerts-advice-view';

  static const reportsView = '/reports-view';

  static const priceCalculatorView = '/price-calculator-view';

  static const productDetailView = '/product-detail-view';

  static const versionDetailView = '/version-detail-view';

  static const versionEditorView = '/version-editor-view';

  static const compareVersionsView = '/compare-versions-view';

  static const productEditorView = '/product-editor-view';

  static const recipeReadyView = '/recipe-ready-view';

  static const supplyDetailView = '/supply-detail-view';

  static const supplyEditorView = '/supply-editor-view';

  static const shoppingListView = '/shopping-list-view';

  static const stockCountView = '/stock-count-view';

  static const placesView = '/places-view';

  static const placeEditorView = '/place-editor-view';

  static const placeDetailView = '/place-detail-view';

  static const placeReturnView = '/place-return-view';

  static const batchDetailView = '/batch-detail-view';

  static const batchEventsView = '/batch-events-view';

  static const mixedSaleView = '/mixed-sale-view';

  static const saleDetailView = '/sale-detail-view';

  static const lossView = '/loss-view';

  static const componentGalleryView = '/component-gallery-view';

  static const all = <String>{
    welcomeView,
    shellView,
    bakeSelectView,
    bakeIngredientsView,
    bakeOvenView,
    recordBatchView,
    ovenTimerView,
    qualityCheckView,
    quickSaleView,
    deliverView,
    settlementView,
    quickPurchaseView,
    settingsView,
    guideHubView,
    notificationPermissionView,
    alertsAdviceView,
    reportsView,
    priceCalculatorView,
    productDetailView,
    versionDetailView,
    versionEditorView,
    compareVersionsView,
    productEditorView,
    recipeReadyView,
    supplyDetailView,
    supplyEditorView,
    shoppingListView,
    stockCountView,
    placesView,
    placeEditorView,
    placeDetailView,
    placeReturnView,
    batchDetailView,
    batchEventsView,
    mixedSaleView,
    saleDetailView,
    lossView,
    componentGalleryView,
  };
}

class StackedRouter extends _i1.RouterBase {
  final _routes = <_i1.RouteDef>[
    _i1.RouteDef(Routes.welcomeView, page: _i2.WelcomeView),
    _i1.RouteDef(Routes.shellView, page: _i3.ShellView),
    _i1.RouteDef(Routes.bakeSelectView, page: _i4.BakeSelectView),
    _i1.RouteDef(Routes.bakeIngredientsView, page: _i5.BakeIngredientsView),
    _i1.RouteDef(Routes.bakeOvenView, page: _i6.BakeOvenView),
    _i1.RouteDef(Routes.recordBatchView, page: _i7.RecordBatchView),
    _i1.RouteDef(Routes.ovenTimerView, page: _i8.OvenTimerView),
    _i1.RouteDef(Routes.qualityCheckView, page: _i9.QualityCheckView),
    _i1.RouteDef(Routes.quickSaleView, page: _i10.QuickSaleView),
    _i1.RouteDef(Routes.deliverView, page: _i11.DeliverView),
    _i1.RouteDef(Routes.settlementView, page: _i12.SettlementView),
    _i1.RouteDef(Routes.quickPurchaseView, page: _i13.QuickPurchaseView),
    _i1.RouteDef(Routes.settingsView, page: _i14.SettingsView),
    _i1.RouteDef(Routes.guideHubView, page: _i15.GuideHubView),
    _i1.RouteDef(
      Routes.notificationPermissionView,
      page: _i16.NotificationPermissionView,
    ),
    _i1.RouteDef(Routes.alertsAdviceView, page: _i17.AlertsAdviceView),
    _i1.RouteDef(Routes.reportsView, page: _i18.ReportsView),
    _i1.RouteDef(Routes.priceCalculatorView, page: _i19.PriceCalculatorView),
    _i1.RouteDef(Routes.productDetailView, page: _i20.ProductDetailView),
    _i1.RouteDef(Routes.versionDetailView, page: _i21.VersionDetailView),
    _i1.RouteDef(Routes.versionEditorView, page: _i22.VersionEditorView),
    _i1.RouteDef(Routes.compareVersionsView, page: _i23.CompareVersionsView),
    _i1.RouteDef(Routes.productEditorView, page: _i24.ProductEditorView),
    _i1.RouteDef(Routes.recipeReadyView, page: _i25.RecipeReadyView),
    _i1.RouteDef(Routes.supplyDetailView, page: _i26.SupplyDetailView),
    _i1.RouteDef(Routes.supplyEditorView, page: _i27.SupplyEditorView),
    _i1.RouteDef(Routes.shoppingListView, page: _i28.ShoppingListView),
    _i1.RouteDef(Routes.stockCountView, page: _i29.StockCountView),
    _i1.RouteDef(Routes.placesView, page: _i30.PlacesView),
    _i1.RouteDef(Routes.placeEditorView, page: _i31.PlaceEditorView),
    _i1.RouteDef(Routes.placeDetailView, page: _i32.PlaceDetailView),
    _i1.RouteDef(Routes.placeReturnView, page: _i33.PlaceReturnView),
    _i1.RouteDef(Routes.batchDetailView, page: _i34.BatchDetailView),
    _i1.RouteDef(Routes.batchEventsView, page: _i35.BatchEventsView),
    _i1.RouteDef(Routes.mixedSaleView, page: _i36.MixedSaleView),
    _i1.RouteDef(Routes.saleDetailView, page: _i37.SaleDetailView),
    _i1.RouteDef(Routes.lossView, page: _i38.LossView),
    _i1.RouteDef(Routes.componentGalleryView, page: _i39.ComponentGalleryView),
  ];

  final _pagesMap = <Type, _i1.StackedRouteFactory>{
    _i2.WelcomeView: (data) {
      final args = data.getArgs<WelcomeViewArguments>(
        orElse: () => const WelcomeViewArguments(),
      );
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i2.WelcomeView(key: args.key, afterGuide: args.afterGuide),
        settings: data,
      );
    },
    _i3.ShellView: (data) {
      final args = data.getArgs<ShellViewArguments>(
        orElse: () => const ShellViewArguments(),
      );
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i3.ShellView(key: args.key),
        settings: data,
      );
    },
    _i4.BakeSelectView: (data) {
      final args = data.getArgs<BakeSelectViewArguments>(
        orElse: () => const BakeSelectViewArguments(),
      );
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i4.BakeSelectView(key: args.key),
        settings: data,
      );
    },
    _i5.BakeIngredientsView: (data) {
      final args = data.getArgs<BakeIngredientsViewArguments>(nullOk: false);
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i5.BakeIngredientsView(
          key: args.key,
          draft: args.draft,
          previousBatchNumber: args.previousBatchNumber,
          inheritedStages: args.inheritedStages,
        ),
        settings: data,
      );
    },
    _i6.BakeOvenView: (data) {
      final args = data.getArgs<BakeOvenViewArguments>(nullOk: false);
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i6.BakeOvenView(
          key: args.key,
          draft: args.draft,
          previousBatchNumber: args.previousBatchNumber,
          inheritedStages: args.inheritedStages,
        ),
        settings: data,
      );
    },
    _i7.RecordBatchView: (data) {
      final args = data.getArgs<RecordBatchViewArguments>(nullOk: false);
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i7.RecordBatchView(key: args.key, draft: args.draft),
        settings: data,
      );
    },
    _i8.OvenTimerView: (data) {
      final args = data.getArgs<OvenTimerViewArguments>(nullOk: false);
      return _i40.PageRouteBuilder<dynamic>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            _i8.OvenTimerView(key: args.key, batchId: args.batchId),
        settings: data,
        transitionsBuilder: data.transition ?? _i41.AppRouteTransitions.slideUp,
        transitionDuration: const Duration(milliseconds: 380),
        reverseTransitionDuration: const Duration(milliseconds: 280),
      );
    },
    _i9.QualityCheckView: (data) {
      final args = data.getArgs<QualityCheckViewArguments>(nullOk: false);
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i9.QualityCheckView(key: args.key, batchId: args.batchId),
        settings: data,
      );
    },
    _i10.QuickSaleView: (data) {
      final args = data.getArgs<QuickSaleViewArguments>(
        orElse: () => const QuickSaleViewArguments(),
      );
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i10.QuickSaleView(
          key: args.key,
          initialProductId: args.initialProductId,
        ),
        settings: data,
      );
    },
    _i11.DeliverView: (data) {
      final args = data.getArgs<DeliverViewArguments>(
        orElse: () => const DeliverViewArguments(),
      );
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i11.DeliverView(
          key: args.key,
          initialSellingPointId: args.initialSellingPointId,
          prefillProductId: args.prefillProductId,
          prefillUnits: args.prefillUnits,
        ),
        settings: data,
      );
    },
    _i12.SettlementView: (data) {
      final args = data.getArgs<SettlementViewArguments>(
        orElse: () => const SettlementViewArguments(),
      );
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i12.SettlementView(
          key: args.key,
          initialSellingPointId: args.initialSellingPointId,
        ),
        settings: data,
      );
    },
    _i13.QuickPurchaseView: (data) {
      final args = data.getArgs<QuickPurchaseViewArguments>(
        orElse: () => const QuickPurchaseViewArguments(),
      );
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i13.QuickPurchaseView(
          key: args.key,
          initialSupplyId: args.initialSupplyId,
          queuedSupplyIds: args.queuedSupplyIds,
        ),
        settings: data,
      );
    },
    _i14.SettingsView: (data) {
      final args = data.getArgs<SettingsViewArguments>(
        orElse: () => const SettingsViewArguments(),
      );
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i14.SettingsView(key: args.key),
        settings: data,
      );
    },
    _i15.GuideHubView: (data) {
      final args = data.getArgs<GuideHubViewArguments>(
        orElse: () => const GuideHubViewArguments(),
      );
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i15.GuideHubView(key: args.key),
        settings: data,
      );
    },
    _i16.NotificationPermissionView: (data) {
      final args = data.getArgs<NotificationPermissionViewArguments>(
        orElse: () => const NotificationPermissionViewArguments(),
      );
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i16.NotificationPermissionView(
          key: args.key,
          fromBakeFlow: args.fromBakeFlow,
          autoContinue: args.autoContinue,
        ),
        settings: data,
      );
    },
    _i17.AlertsAdviceView: (data) {
      final args = data.getArgs<AlertsAdviceViewArguments>(
        orElse: () => const AlertsAdviceViewArguments(),
      );
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i17.AlertsAdviceView(key: args.key),
        settings: data,
      );
    },
    _i18.ReportsView: (data) {
      final args = data.getArgs<ReportsViewArguments>(
        orElse: () => const ReportsViewArguments(),
      );
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i18.ReportsView(key: args.key),
        settings: data,
      );
    },
    _i19.PriceCalculatorView: (data) {
      final args = data.getArgs<PriceCalculatorViewArguments>(
        orElse: () => const PriceCalculatorViewArguments(),
      );
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i19.PriceCalculatorView(
          key: args.key,
          initialProductId: args.initialProductId,
          initialVersionId: args.initialVersionId,
        ),
        settings: data,
      );
    },
    _i20.ProductDetailView: (data) {
      final args = data.getArgs<ProductDetailViewArguments>(nullOk: false);
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i20.ProductDetailView(key: args.key, productId: args.productId),
        settings: data,
      );
    },
    _i21.VersionDetailView: (data) {
      final args = data.getArgs<VersionDetailViewArguments>(nullOk: false);
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i21.VersionDetailView(key: args.key, versionId: args.versionId),
        settings: data,
      );
    },
    _i22.VersionEditorView: (data) {
      final args = data.getArgs<VersionEditorViewArguments>(nullOk: false);
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i22.VersionEditorView(
          key: args.key,
          productId: args.productId,
          baseVersionId: args.baseVersionId,
          isInitialVersion: args.isInitialVersion,
        ),
        settings: data,
      );
    },
    _i23.CompareVersionsView: (data) {
      final args = data.getArgs<CompareVersionsViewArguments>(nullOk: false);
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i23.CompareVersionsView(
          key: args.key,
          productId: args.productId,
          initialVersionIds: args.initialVersionIds,
        ),
        settings: data,
      );
    },
    _i24.ProductEditorView: (data) {
      final args = data.getArgs<ProductEditorViewArguments>(
        orElse: () => const ProductEditorViewArguments(),
      );
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i24.ProductEditorView(key: args.key, productId: args.productId),
        settings: data,
      );
    },
    _i25.RecipeReadyView: (data) {
      final args = data.getArgs<RecipeReadyViewArguments>(nullOk: false);
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i25.RecipeReadyView(key: args.key, versionId: args.versionId),
        settings: data,
      );
    },
    _i26.SupplyDetailView: (data) {
      final args = data.getArgs<SupplyDetailViewArguments>(nullOk: false);
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i26.SupplyDetailView(key: args.key, supplyId: args.supplyId),
        settings: data,
      );
    },
    _i27.SupplyEditorView: (data) {
      final args = data.getArgs<SupplyEditorViewArguments>(
        orElse: () => const SupplyEditorViewArguments(),
      );
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i27.SupplyEditorView(key: args.key, supplyId: args.supplyId),
        settings: data,
      );
    },
    _i28.ShoppingListView: (data) {
      final args = data.getArgs<ShoppingListViewArguments>(
        orElse: () => const ShoppingListViewArguments(),
      );
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i28.ShoppingListView(key: args.key),
        settings: data,
      );
    },
    _i29.StockCountView: (data) {
      final args = data.getArgs<StockCountViewArguments>(nullOk: false);
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i29.StockCountView(key: args.key, supplyId: args.supplyId),
        settings: data,
      );
    },
    _i30.PlacesView: (data) {
      final args = data.getArgs<PlacesViewArguments>(
        orElse: () => const PlacesViewArguments(),
      );
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i30.PlacesView(key: args.key),
        settings: data,
      );
    },
    _i31.PlaceEditorView: (data) {
      final args = data.getArgs<PlaceEditorViewArguments>(
        orElse: () => const PlaceEditorViewArguments(),
      );
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i31.PlaceEditorView(
          key: args.key,
          sellingPointId: args.sellingPointId,
        ),
        settings: data,
      );
    },
    _i32.PlaceDetailView: (data) {
      final args = data.getArgs<PlaceDetailViewArguments>(nullOk: false);
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i32.PlaceDetailView(
          key: args.key,
          sellingPointId: args.sellingPointId,
        ),
        settings: data,
      );
    },
    _i33.PlaceReturnView: (data) {
      final args = data.getArgs<PlaceReturnViewArguments>(nullOk: false);
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i33.PlaceReturnView(
          key: args.key,
          sellingPointId: args.sellingPointId,
        ),
        settings: data,
      );
    },
    _i34.BatchDetailView: (data) {
      final args = data.getArgs<BatchDetailViewArguments>(nullOk: false);
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i34.BatchDetailView(key: args.key, batchId: args.batchId),
        settings: data,
      );
    },
    _i35.BatchEventsView: (data) {
      final args = data.getArgs<BatchEventsViewArguments>(nullOk: false);
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i35.BatchEventsView(key: args.key, batchId: args.batchId),
        settings: data,
      );
    },
    _i36.MixedSaleView: (data) {
      final args = data.getArgs<MixedSaleViewArguments>(
        orElse: () => const MixedSaleViewArguments(),
      );
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i36.MixedSaleView(key: args.key),
        settings: data,
      );
    },
    _i37.SaleDetailView: (data) {
      final args = data.getArgs<SaleDetailViewArguments>(nullOk: false);
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i37.SaleDetailView(
          key: args.key,
          saleOrGroupId: args.saleOrGroupId,
        ),
        settings: data,
      );
    },
    _i38.LossView: (data) {
      final args = data.getArgs<LossViewArguments>(
        orElse: () => const LossViewArguments(),
      );
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i38.LossView(
          key: args.key,
          initialSellingPointId: args.initialSellingPointId,
          initialProductId: args.initialProductId,
          initialReason: args.initialReason,
        ),
        settings: data,
      );
    },
    _i39.ComponentGalleryView: (data) {
      final args = data.getArgs<ComponentGalleryViewArguments>(
        orElse: () => const ComponentGalleryViewArguments(),
      );
      return _i40.MaterialPageRoute<dynamic>(
        builder: (context) => _i39.ComponentGalleryView(key: args.key),
        settings: data,
      );
    },
  };

  @override
  List<_i1.RouteDef> get routes => _routes;

  @override
  Map<Type, _i1.StackedRouteFactory> get pagesMap => _pagesMap;
}

class WelcomeViewArguments {
  const WelcomeViewArguments({this.key, this.afterGuide = false});

  final _i40.Key? key;

  final bool afterGuide;

  @override
  String toString() {
    return '{"key": "$key", "afterGuide": "$afterGuide"}';
  }

  @override
  bool operator ==(covariant WelcomeViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.afterGuide == afterGuide;
  }

  @override
  int get hashCode {
    return key.hashCode ^ afterGuide.hashCode;
  }
}

class ShellViewArguments {
  const ShellViewArguments({this.key});

  final _i40.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant ShellViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class BakeSelectViewArguments {
  const BakeSelectViewArguments({this.key});

  final _i40.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant BakeSelectViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class BakeIngredientsViewArguments {
  const BakeIngredientsViewArguments({
    this.key,
    required this.draft,
    this.previousBatchNumber,
    this.inheritedStages = false,
  });

  final _i40.Key? key;

  final _i42.NewBatchDraft draft;

  final int? previousBatchNumber;

  final bool inheritedStages;

  @override
  String toString() {
    return '{"key": "$key", "draft": "$draft", "previousBatchNumber": "$previousBatchNumber", "inheritedStages": "$inheritedStages"}';
  }

  @override
  bool operator ==(covariant BakeIngredientsViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key &&
        other.draft == draft &&
        other.previousBatchNumber == previousBatchNumber &&
        other.inheritedStages == inheritedStages;
  }

  @override
  int get hashCode {
    return key.hashCode ^
        draft.hashCode ^
        previousBatchNumber.hashCode ^
        inheritedStages.hashCode;
  }
}

class BakeOvenViewArguments {
  const BakeOvenViewArguments({
    this.key,
    required this.draft,
    this.previousBatchNumber,
    this.inheritedStages = false,
  });

  final _i40.Key? key;

  final _i42.NewBatchDraft draft;

  final int? previousBatchNumber;

  final bool inheritedStages;

  @override
  String toString() {
    return '{"key": "$key", "draft": "$draft", "previousBatchNumber": "$previousBatchNumber", "inheritedStages": "$inheritedStages"}';
  }

  @override
  bool operator ==(covariant BakeOvenViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key &&
        other.draft == draft &&
        other.previousBatchNumber == previousBatchNumber &&
        other.inheritedStages == inheritedStages;
  }

  @override
  int get hashCode {
    return key.hashCode ^
        draft.hashCode ^
        previousBatchNumber.hashCode ^
        inheritedStages.hashCode;
  }
}

class RecordBatchViewArguments {
  const RecordBatchViewArguments({this.key, required this.draft});

  final _i40.Key? key;

  final _i42.NewBatchDraft draft;

  @override
  String toString() {
    return '{"key": "$key", "draft": "$draft"}';
  }

  @override
  bool operator ==(covariant RecordBatchViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.draft == draft;
  }

  @override
  int get hashCode {
    return key.hashCode ^ draft.hashCode;
  }
}

class OvenTimerViewArguments {
  const OvenTimerViewArguments({this.key, required this.batchId});

  final _i40.Key? key;

  final String batchId;

  @override
  String toString() {
    return '{"key": "$key", "batchId": "$batchId"}';
  }

  @override
  bool operator ==(covariant OvenTimerViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.batchId == batchId;
  }

  @override
  int get hashCode {
    return key.hashCode ^ batchId.hashCode;
  }
}

class QualityCheckViewArguments {
  const QualityCheckViewArguments({this.key, required this.batchId});

  final _i40.Key? key;

  final String batchId;

  @override
  String toString() {
    return '{"key": "$key", "batchId": "$batchId"}';
  }

  @override
  bool operator ==(covariant QualityCheckViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.batchId == batchId;
  }

  @override
  int get hashCode {
    return key.hashCode ^ batchId.hashCode;
  }
}

class QuickSaleViewArguments {
  const QuickSaleViewArguments({this.key, this.initialProductId});

  final _i40.Key? key;

  final String? initialProductId;

  @override
  String toString() {
    return '{"key": "$key", "initialProductId": "$initialProductId"}';
  }

  @override
  bool operator ==(covariant QuickSaleViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.initialProductId == initialProductId;
  }

  @override
  int get hashCode {
    return key.hashCode ^ initialProductId.hashCode;
  }
}

class DeliverViewArguments {
  const DeliverViewArguments({
    this.key,
    this.initialSellingPointId,
    this.prefillProductId,
    this.prefillUnits,
  });

  final _i40.Key? key;

  final String? initialSellingPointId;

  final String? prefillProductId;

  final int? prefillUnits;

  @override
  String toString() {
    return '{"key": "$key", "initialSellingPointId": "$initialSellingPointId", "prefillProductId": "$prefillProductId", "prefillUnits": "$prefillUnits"}';
  }

  @override
  bool operator ==(covariant DeliverViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key &&
        other.initialSellingPointId == initialSellingPointId &&
        other.prefillProductId == prefillProductId &&
        other.prefillUnits == prefillUnits;
  }

  @override
  int get hashCode {
    return key.hashCode ^
        initialSellingPointId.hashCode ^
        prefillProductId.hashCode ^
        prefillUnits.hashCode;
  }
}

class SettlementViewArguments {
  const SettlementViewArguments({this.key, this.initialSellingPointId});

  final _i40.Key? key;

  final String? initialSellingPointId;

  @override
  String toString() {
    return '{"key": "$key", "initialSellingPointId": "$initialSellingPointId"}';
  }

  @override
  bool operator ==(covariant SettlementViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key &&
        other.initialSellingPointId == initialSellingPointId;
  }

  @override
  int get hashCode {
    return key.hashCode ^ initialSellingPointId.hashCode;
  }
}

class QuickPurchaseViewArguments {
  const QuickPurchaseViewArguments({
    this.key,
    this.initialSupplyId,
    this.queuedSupplyIds,
  });

  final _i40.Key? key;

  final String? initialSupplyId;

  final List<String>? queuedSupplyIds;

  @override
  String toString() {
    return '{"key": "$key", "initialSupplyId": "$initialSupplyId", "queuedSupplyIds": "$queuedSupplyIds"}';
  }

  @override
  bool operator ==(covariant QuickPurchaseViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key &&
        other.initialSupplyId == initialSupplyId &&
        other.queuedSupplyIds == queuedSupplyIds;
  }

  @override
  int get hashCode {
    return key.hashCode ^ initialSupplyId.hashCode ^ queuedSupplyIds.hashCode;
  }
}

class SettingsViewArguments {
  const SettingsViewArguments({this.key});

  final _i40.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant SettingsViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class GuideHubViewArguments {
  const GuideHubViewArguments({this.key});

  final _i40.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant GuideHubViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class NotificationPermissionViewArguments {
  const NotificationPermissionViewArguments({
    this.key,
    this.fromBakeFlow = false,
    this.autoContinue = false,
  });

  final _i40.Key? key;

  final bool fromBakeFlow;

  final bool autoContinue;

  @override
  String toString() {
    return '{"key": "$key", "fromBakeFlow": "$fromBakeFlow", "autoContinue": "$autoContinue"}';
  }

  @override
  bool operator ==(covariant NotificationPermissionViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key &&
        other.fromBakeFlow == fromBakeFlow &&
        other.autoContinue == autoContinue;
  }

  @override
  int get hashCode {
    return key.hashCode ^ fromBakeFlow.hashCode ^ autoContinue.hashCode;
  }
}

class AlertsAdviceViewArguments {
  const AlertsAdviceViewArguments({this.key});

  final _i40.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant AlertsAdviceViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class ReportsViewArguments {
  const ReportsViewArguments({this.key});

  final _i40.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant ReportsViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class PriceCalculatorViewArguments {
  const PriceCalculatorViewArguments({
    this.key,
    this.initialProductId,
    this.initialVersionId,
  });

  final _i40.Key? key;

  final String? initialProductId;

  final String? initialVersionId;

  @override
  String toString() {
    return '{"key": "$key", "initialProductId": "$initialProductId", "initialVersionId": "$initialVersionId"}';
  }

  @override
  bool operator ==(covariant PriceCalculatorViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key &&
        other.initialProductId == initialProductId &&
        other.initialVersionId == initialVersionId;
  }

  @override
  int get hashCode {
    return key.hashCode ^ initialProductId.hashCode ^ initialVersionId.hashCode;
  }
}

class ProductDetailViewArguments {
  const ProductDetailViewArguments({this.key, required this.productId});

  final _i40.Key? key;

  final String productId;

  @override
  String toString() {
    return '{"key": "$key", "productId": "$productId"}';
  }

  @override
  bool operator ==(covariant ProductDetailViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.productId == productId;
  }

  @override
  int get hashCode {
    return key.hashCode ^ productId.hashCode;
  }
}

class VersionDetailViewArguments {
  const VersionDetailViewArguments({this.key, required this.versionId});

  final _i40.Key? key;

  final String versionId;

  @override
  String toString() {
    return '{"key": "$key", "versionId": "$versionId"}';
  }

  @override
  bool operator ==(covariant VersionDetailViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.versionId == versionId;
  }

  @override
  int get hashCode {
    return key.hashCode ^ versionId.hashCode;
  }
}

class VersionEditorViewArguments {
  const VersionEditorViewArguments({
    this.key,
    required this.productId,
    this.baseVersionId,
    this.isInitialVersion = false,
  });

  final _i40.Key? key;

  final String productId;

  final String? baseVersionId;

  final bool isInitialVersion;

  @override
  String toString() {
    return '{"key": "$key", "productId": "$productId", "baseVersionId": "$baseVersionId", "isInitialVersion": "$isInitialVersion"}';
  }

  @override
  bool operator ==(covariant VersionEditorViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key &&
        other.productId == productId &&
        other.baseVersionId == baseVersionId &&
        other.isInitialVersion == isInitialVersion;
  }

  @override
  int get hashCode {
    return key.hashCode ^
        productId.hashCode ^
        baseVersionId.hashCode ^
        isInitialVersion.hashCode;
  }
}

class CompareVersionsViewArguments {
  const CompareVersionsViewArguments({
    this.key,
    required this.productId,
    this.initialVersionIds = const [],
  });

  final _i40.Key? key;

  final String productId;

  final List<String> initialVersionIds;

  @override
  String toString() {
    return '{"key": "$key", "productId": "$productId", "initialVersionIds": "$initialVersionIds"}';
  }

  @override
  bool operator ==(covariant CompareVersionsViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key &&
        other.productId == productId &&
        other.initialVersionIds == initialVersionIds;
  }

  @override
  int get hashCode {
    return key.hashCode ^ productId.hashCode ^ initialVersionIds.hashCode;
  }
}

class ProductEditorViewArguments {
  const ProductEditorViewArguments({this.key, this.productId});

  final _i40.Key? key;

  final String? productId;

  @override
  String toString() {
    return '{"key": "$key", "productId": "$productId"}';
  }

  @override
  bool operator ==(covariant ProductEditorViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.productId == productId;
  }

  @override
  int get hashCode {
    return key.hashCode ^ productId.hashCode;
  }
}

class RecipeReadyViewArguments {
  const RecipeReadyViewArguments({this.key, required this.versionId});

  final _i40.Key? key;

  final String versionId;

  @override
  String toString() {
    return '{"key": "$key", "versionId": "$versionId"}';
  }

  @override
  bool operator ==(covariant RecipeReadyViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.versionId == versionId;
  }

  @override
  int get hashCode {
    return key.hashCode ^ versionId.hashCode;
  }
}

class SupplyDetailViewArguments {
  const SupplyDetailViewArguments({this.key, required this.supplyId});

  final _i40.Key? key;

  final String supplyId;

  @override
  String toString() {
    return '{"key": "$key", "supplyId": "$supplyId"}';
  }

  @override
  bool operator ==(covariant SupplyDetailViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.supplyId == supplyId;
  }

  @override
  int get hashCode {
    return key.hashCode ^ supplyId.hashCode;
  }
}

class SupplyEditorViewArguments {
  const SupplyEditorViewArguments({this.key, this.supplyId});

  final _i40.Key? key;

  final String? supplyId;

  @override
  String toString() {
    return '{"key": "$key", "supplyId": "$supplyId"}';
  }

  @override
  bool operator ==(covariant SupplyEditorViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.supplyId == supplyId;
  }

  @override
  int get hashCode {
    return key.hashCode ^ supplyId.hashCode;
  }
}

class ShoppingListViewArguments {
  const ShoppingListViewArguments({this.key});

  final _i40.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant ShoppingListViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class StockCountViewArguments {
  const StockCountViewArguments({this.key, required this.supplyId});

  final _i40.Key? key;

  final String supplyId;

  @override
  String toString() {
    return '{"key": "$key", "supplyId": "$supplyId"}';
  }

  @override
  bool operator ==(covariant StockCountViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.supplyId == supplyId;
  }

  @override
  int get hashCode {
    return key.hashCode ^ supplyId.hashCode;
  }
}

class PlacesViewArguments {
  const PlacesViewArguments({this.key});

  final _i40.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant PlacesViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class PlaceEditorViewArguments {
  const PlaceEditorViewArguments({this.key, this.sellingPointId});

  final _i40.Key? key;

  final String? sellingPointId;

  @override
  String toString() {
    return '{"key": "$key", "sellingPointId": "$sellingPointId"}';
  }

  @override
  bool operator ==(covariant PlaceEditorViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.sellingPointId == sellingPointId;
  }

  @override
  int get hashCode {
    return key.hashCode ^ sellingPointId.hashCode;
  }
}

class PlaceDetailViewArguments {
  const PlaceDetailViewArguments({this.key, required this.sellingPointId});

  final _i40.Key? key;

  final String sellingPointId;

  @override
  String toString() {
    return '{"key": "$key", "sellingPointId": "$sellingPointId"}';
  }

  @override
  bool operator ==(covariant PlaceDetailViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.sellingPointId == sellingPointId;
  }

  @override
  int get hashCode {
    return key.hashCode ^ sellingPointId.hashCode;
  }
}

class PlaceReturnViewArguments {
  const PlaceReturnViewArguments({this.key, required this.sellingPointId});

  final _i40.Key? key;

  final String sellingPointId;

  @override
  String toString() {
    return '{"key": "$key", "sellingPointId": "$sellingPointId"}';
  }

  @override
  bool operator ==(covariant PlaceReturnViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.sellingPointId == sellingPointId;
  }

  @override
  int get hashCode {
    return key.hashCode ^ sellingPointId.hashCode;
  }
}

class BatchDetailViewArguments {
  const BatchDetailViewArguments({this.key, required this.batchId});

  final _i40.Key? key;

  final String batchId;

  @override
  String toString() {
    return '{"key": "$key", "batchId": "$batchId"}';
  }

  @override
  bool operator ==(covariant BatchDetailViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.batchId == batchId;
  }

  @override
  int get hashCode {
    return key.hashCode ^ batchId.hashCode;
  }
}

class BatchEventsViewArguments {
  const BatchEventsViewArguments({this.key, required this.batchId});

  final _i40.Key? key;

  final String batchId;

  @override
  String toString() {
    return '{"key": "$key", "batchId": "$batchId"}';
  }

  @override
  bool operator ==(covariant BatchEventsViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.batchId == batchId;
  }

  @override
  int get hashCode {
    return key.hashCode ^ batchId.hashCode;
  }
}

class MixedSaleViewArguments {
  const MixedSaleViewArguments({this.key});

  final _i40.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant MixedSaleViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class SaleDetailViewArguments {
  const SaleDetailViewArguments({this.key, required this.saleOrGroupId});

  final _i40.Key? key;

  final String saleOrGroupId;

  @override
  String toString() {
    return '{"key": "$key", "saleOrGroupId": "$saleOrGroupId"}';
  }

  @override
  bool operator ==(covariant SaleDetailViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.saleOrGroupId == saleOrGroupId;
  }

  @override
  int get hashCode {
    return key.hashCode ^ saleOrGroupId.hashCode;
  }
}

class LossViewArguments {
  const LossViewArguments({
    this.key,
    this.initialSellingPointId,
    this.initialProductId,
    this.initialReason,
  });

  final _i40.Key? key;

  final String? initialSellingPointId;

  final String? initialProductId;

  final _i43.LossReason? initialReason;

  @override
  String toString() {
    return '{"key": "$key", "initialSellingPointId": "$initialSellingPointId", "initialProductId": "$initialProductId", "initialReason": "$initialReason"}';
  }

  @override
  bool operator ==(covariant LossViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key &&
        other.initialSellingPointId == initialSellingPointId &&
        other.initialProductId == initialProductId &&
        other.initialReason == initialReason;
  }

  @override
  int get hashCode {
    return key.hashCode ^
        initialSellingPointId.hashCode ^
        initialProductId.hashCode ^
        initialReason.hashCode;
  }
}

class ComponentGalleryViewArguments {
  const ComponentGalleryViewArguments({this.key});

  final _i40.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant ComponentGalleryViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

extension NavigatorStateExtension on _i44.NavigationService {
  Future<dynamic> navigateToWelcomeView({
    _i40.Key? key,
    bool afterGuide = false,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.welcomeView,
      arguments: WelcomeViewArguments(key: key, afterGuide: afterGuide),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToShellView({
    _i40.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.shellView,
      arguments: ShellViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToBakeSelectView({
    _i40.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.bakeSelectView,
      arguments: BakeSelectViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToBakeIngredientsView({
    _i40.Key? key,
    required _i42.NewBatchDraft draft,
    int? previousBatchNumber,
    bool inheritedStages = false,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.bakeIngredientsView,
      arguments: BakeIngredientsViewArguments(
        key: key,
        draft: draft,
        previousBatchNumber: previousBatchNumber,
        inheritedStages: inheritedStages,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToBakeOvenView({
    _i40.Key? key,
    required _i42.NewBatchDraft draft,
    int? previousBatchNumber,
    bool inheritedStages = false,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.bakeOvenView,
      arguments: BakeOvenViewArguments(
        key: key,
        draft: draft,
        previousBatchNumber: previousBatchNumber,
        inheritedStages: inheritedStages,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToRecordBatchView({
    _i40.Key? key,
    required _i42.NewBatchDraft draft,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.recordBatchView,
      arguments: RecordBatchViewArguments(key: key, draft: draft),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToOvenTimerView({
    _i40.Key? key,
    required String batchId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.ovenTimerView,
      arguments: OvenTimerViewArguments(key: key, batchId: batchId),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToQualityCheckView({
    _i40.Key? key,
    required String batchId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.qualityCheckView,
      arguments: QualityCheckViewArguments(key: key, batchId: batchId),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToQuickSaleView({
    _i40.Key? key,
    String? initialProductId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.quickSaleView,
      arguments: QuickSaleViewArguments(
        key: key,
        initialProductId: initialProductId,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToDeliverView({
    _i40.Key? key,
    String? initialSellingPointId,
    String? prefillProductId,
    int? prefillUnits,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.deliverView,
      arguments: DeliverViewArguments(
        key: key,
        initialSellingPointId: initialSellingPointId,
        prefillProductId: prefillProductId,
        prefillUnits: prefillUnits,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToSettlementView({
    _i40.Key? key,
    String? initialSellingPointId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.settlementView,
      arguments: SettlementViewArguments(
        key: key,
        initialSellingPointId: initialSellingPointId,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToQuickPurchaseView({
    _i40.Key? key,
    String? initialSupplyId,
    List<String>? queuedSupplyIds,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.quickPurchaseView,
      arguments: QuickPurchaseViewArguments(
        key: key,
        initialSupplyId: initialSupplyId,
        queuedSupplyIds: queuedSupplyIds,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToSettingsView({
    _i40.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.settingsView,
      arguments: SettingsViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToGuideHubView({
    _i40.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.guideHubView,
      arguments: GuideHubViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToNotificationPermissionView({
    _i40.Key? key,
    bool fromBakeFlow = false,
    bool autoContinue = false,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.notificationPermissionView,
      arguments: NotificationPermissionViewArguments(
        key: key,
        fromBakeFlow: fromBakeFlow,
        autoContinue: autoContinue,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToAlertsAdviceView({
    _i40.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.alertsAdviceView,
      arguments: AlertsAdviceViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToReportsView({
    _i40.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.reportsView,
      arguments: ReportsViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToPriceCalculatorView({
    _i40.Key? key,
    String? initialProductId,
    String? initialVersionId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.priceCalculatorView,
      arguments: PriceCalculatorViewArguments(
        key: key,
        initialProductId: initialProductId,
        initialVersionId: initialVersionId,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToProductDetailView({
    _i40.Key? key,
    required String productId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.productDetailView,
      arguments: ProductDetailViewArguments(key: key, productId: productId),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToVersionDetailView({
    _i40.Key? key,
    required String versionId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.versionDetailView,
      arguments: VersionDetailViewArguments(key: key, versionId: versionId),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToVersionEditorView({
    _i40.Key? key,
    required String productId,
    String? baseVersionId,
    bool isInitialVersion = false,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.versionEditorView,
      arguments: VersionEditorViewArguments(
        key: key,
        productId: productId,
        baseVersionId: baseVersionId,
        isInitialVersion: isInitialVersion,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToCompareVersionsView({
    _i40.Key? key,
    required String productId,
    List<String> initialVersionIds = const [],
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.compareVersionsView,
      arguments: CompareVersionsViewArguments(
        key: key,
        productId: productId,
        initialVersionIds: initialVersionIds,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToProductEditorView({
    _i40.Key? key,
    String? productId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.productEditorView,
      arguments: ProductEditorViewArguments(key: key, productId: productId),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToRecipeReadyView({
    _i40.Key? key,
    required String versionId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.recipeReadyView,
      arguments: RecipeReadyViewArguments(key: key, versionId: versionId),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToSupplyDetailView({
    _i40.Key? key,
    required String supplyId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.supplyDetailView,
      arguments: SupplyDetailViewArguments(key: key, supplyId: supplyId),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToSupplyEditorView({
    _i40.Key? key,
    String? supplyId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.supplyEditorView,
      arguments: SupplyEditorViewArguments(key: key, supplyId: supplyId),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToShoppingListView({
    _i40.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.shoppingListView,
      arguments: ShoppingListViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToStockCountView({
    _i40.Key? key,
    required String supplyId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.stockCountView,
      arguments: StockCountViewArguments(key: key, supplyId: supplyId),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToPlacesView({
    _i40.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.placesView,
      arguments: PlacesViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToPlaceEditorView({
    _i40.Key? key,
    String? sellingPointId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.placeEditorView,
      arguments: PlaceEditorViewArguments(
        key: key,
        sellingPointId: sellingPointId,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToPlaceDetailView({
    _i40.Key? key,
    required String sellingPointId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.placeDetailView,
      arguments: PlaceDetailViewArguments(
        key: key,
        sellingPointId: sellingPointId,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToPlaceReturnView({
    _i40.Key? key,
    required String sellingPointId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.placeReturnView,
      arguments: PlaceReturnViewArguments(
        key: key,
        sellingPointId: sellingPointId,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToBatchDetailView({
    _i40.Key? key,
    required String batchId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.batchDetailView,
      arguments: BatchDetailViewArguments(key: key, batchId: batchId),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToBatchEventsView({
    _i40.Key? key,
    required String batchId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.batchEventsView,
      arguments: BatchEventsViewArguments(key: key, batchId: batchId),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToMixedSaleView({
    _i40.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.mixedSaleView,
      arguments: MixedSaleViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToSaleDetailView({
    _i40.Key? key,
    required String saleOrGroupId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.saleDetailView,
      arguments: SaleDetailViewArguments(
        key: key,
        saleOrGroupId: saleOrGroupId,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToLossView({
    _i40.Key? key,
    String? initialSellingPointId,
    String? initialProductId,
    _i43.LossReason? initialReason,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.lossView,
      arguments: LossViewArguments(
        key: key,
        initialSellingPointId: initialSellingPointId,
        initialProductId: initialProductId,
        initialReason: initialReason,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToComponentGalleryView({
    _i40.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.componentGalleryView,
      arguments: ComponentGalleryViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithWelcomeView({
    _i40.Key? key,
    bool afterGuide = false,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.welcomeView,
      arguments: WelcomeViewArguments(key: key, afterGuide: afterGuide),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithShellView({
    _i40.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.shellView,
      arguments: ShellViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithBakeSelectView({
    _i40.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.bakeSelectView,
      arguments: BakeSelectViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithBakeIngredientsView({
    _i40.Key? key,
    required _i42.NewBatchDraft draft,
    int? previousBatchNumber,
    bool inheritedStages = false,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.bakeIngredientsView,
      arguments: BakeIngredientsViewArguments(
        key: key,
        draft: draft,
        previousBatchNumber: previousBatchNumber,
        inheritedStages: inheritedStages,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithBakeOvenView({
    _i40.Key? key,
    required _i42.NewBatchDraft draft,
    int? previousBatchNumber,
    bool inheritedStages = false,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.bakeOvenView,
      arguments: BakeOvenViewArguments(
        key: key,
        draft: draft,
        previousBatchNumber: previousBatchNumber,
        inheritedStages: inheritedStages,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithRecordBatchView({
    _i40.Key? key,
    required _i42.NewBatchDraft draft,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.recordBatchView,
      arguments: RecordBatchViewArguments(key: key, draft: draft),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithOvenTimerView({
    _i40.Key? key,
    required String batchId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.ovenTimerView,
      arguments: OvenTimerViewArguments(key: key, batchId: batchId),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithQualityCheckView({
    _i40.Key? key,
    required String batchId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.qualityCheckView,
      arguments: QualityCheckViewArguments(key: key, batchId: batchId),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithQuickSaleView({
    _i40.Key? key,
    String? initialProductId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.quickSaleView,
      arguments: QuickSaleViewArguments(
        key: key,
        initialProductId: initialProductId,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithDeliverView({
    _i40.Key? key,
    String? initialSellingPointId,
    String? prefillProductId,
    int? prefillUnits,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.deliverView,
      arguments: DeliverViewArguments(
        key: key,
        initialSellingPointId: initialSellingPointId,
        prefillProductId: prefillProductId,
        prefillUnits: prefillUnits,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithSettlementView({
    _i40.Key? key,
    String? initialSellingPointId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.settlementView,
      arguments: SettlementViewArguments(
        key: key,
        initialSellingPointId: initialSellingPointId,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithQuickPurchaseView({
    _i40.Key? key,
    String? initialSupplyId,
    List<String>? queuedSupplyIds,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.quickPurchaseView,
      arguments: QuickPurchaseViewArguments(
        key: key,
        initialSupplyId: initialSupplyId,
        queuedSupplyIds: queuedSupplyIds,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithSettingsView({
    _i40.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.settingsView,
      arguments: SettingsViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithGuideHubView({
    _i40.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.guideHubView,
      arguments: GuideHubViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithNotificationPermissionView({
    _i40.Key? key,
    bool fromBakeFlow = false,
    bool autoContinue = false,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.notificationPermissionView,
      arguments: NotificationPermissionViewArguments(
        key: key,
        fromBakeFlow: fromBakeFlow,
        autoContinue: autoContinue,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithAlertsAdviceView({
    _i40.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.alertsAdviceView,
      arguments: AlertsAdviceViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithReportsView({
    _i40.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.reportsView,
      arguments: ReportsViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithPriceCalculatorView({
    _i40.Key? key,
    String? initialProductId,
    String? initialVersionId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.priceCalculatorView,
      arguments: PriceCalculatorViewArguments(
        key: key,
        initialProductId: initialProductId,
        initialVersionId: initialVersionId,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithProductDetailView({
    _i40.Key? key,
    required String productId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.productDetailView,
      arguments: ProductDetailViewArguments(key: key, productId: productId),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithVersionDetailView({
    _i40.Key? key,
    required String versionId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.versionDetailView,
      arguments: VersionDetailViewArguments(key: key, versionId: versionId),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithVersionEditorView({
    _i40.Key? key,
    required String productId,
    String? baseVersionId,
    bool isInitialVersion = false,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.versionEditorView,
      arguments: VersionEditorViewArguments(
        key: key,
        productId: productId,
        baseVersionId: baseVersionId,
        isInitialVersion: isInitialVersion,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithCompareVersionsView({
    _i40.Key? key,
    required String productId,
    List<String> initialVersionIds = const [],
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.compareVersionsView,
      arguments: CompareVersionsViewArguments(
        key: key,
        productId: productId,
        initialVersionIds: initialVersionIds,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithProductEditorView({
    _i40.Key? key,
    String? productId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.productEditorView,
      arguments: ProductEditorViewArguments(key: key, productId: productId),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithRecipeReadyView({
    _i40.Key? key,
    required String versionId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.recipeReadyView,
      arguments: RecipeReadyViewArguments(key: key, versionId: versionId),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithSupplyDetailView({
    _i40.Key? key,
    required String supplyId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.supplyDetailView,
      arguments: SupplyDetailViewArguments(key: key, supplyId: supplyId),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithSupplyEditorView({
    _i40.Key? key,
    String? supplyId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.supplyEditorView,
      arguments: SupplyEditorViewArguments(key: key, supplyId: supplyId),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithShoppingListView({
    _i40.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.shoppingListView,
      arguments: ShoppingListViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithStockCountView({
    _i40.Key? key,
    required String supplyId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.stockCountView,
      arguments: StockCountViewArguments(key: key, supplyId: supplyId),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithPlacesView({
    _i40.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.placesView,
      arguments: PlacesViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithPlaceEditorView({
    _i40.Key? key,
    String? sellingPointId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.placeEditorView,
      arguments: PlaceEditorViewArguments(
        key: key,
        sellingPointId: sellingPointId,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithPlaceDetailView({
    _i40.Key? key,
    required String sellingPointId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.placeDetailView,
      arguments: PlaceDetailViewArguments(
        key: key,
        sellingPointId: sellingPointId,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithPlaceReturnView({
    _i40.Key? key,
    required String sellingPointId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.placeReturnView,
      arguments: PlaceReturnViewArguments(
        key: key,
        sellingPointId: sellingPointId,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithBatchDetailView({
    _i40.Key? key,
    required String batchId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.batchDetailView,
      arguments: BatchDetailViewArguments(key: key, batchId: batchId),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithBatchEventsView({
    _i40.Key? key,
    required String batchId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.batchEventsView,
      arguments: BatchEventsViewArguments(key: key, batchId: batchId),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithMixedSaleView({
    _i40.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.mixedSaleView,
      arguments: MixedSaleViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithSaleDetailView({
    _i40.Key? key,
    required String saleOrGroupId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.saleDetailView,
      arguments: SaleDetailViewArguments(
        key: key,
        saleOrGroupId: saleOrGroupId,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithLossView({
    _i40.Key? key,
    String? initialSellingPointId,
    String? initialProductId,
    _i43.LossReason? initialReason,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.lossView,
      arguments: LossViewArguments(
        key: key,
        initialSellingPointId: initialSellingPointId,
        initialProductId: initialProductId,
        initialReason: initialReason,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithComponentGalleryView({
    _i40.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.componentGalleryView,
      arguments: ComponentGalleryViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }
}
