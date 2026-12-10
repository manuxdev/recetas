import 'package:recetas/ui/screen/alerts_advice/screens.dart';
import 'package:recetas/ui/screen/bake_ingredients/screens.dart';
import 'package:recetas/ui/screen/bake_oven/screens.dart';
import 'package:recetas/ui/screen/bake_select/screens.dart';
import 'package:recetas/ui/screen/batch_detail/screens.dart';
import 'package:recetas/ui/screen/batch_events/screens.dart';
import 'package:recetas/ui/screen/compare_versions/screens.dart';
import 'package:recetas/ui/screen/component_gallery/screens.dart';
import 'package:recetas/ui/screen/deliver/screens.dart';
import 'package:recetas/ui/screen/guide_hub/screens.dart';
import 'package:recetas/ui/screen/loss/screens.dart';
import 'package:recetas/ui/screen/mixed_sale/screens.dart';
import 'package:recetas/ui/screen/notification_permission/screens.dart';
import 'package:recetas/ui/screen/oven_timer/screens.dart';
import 'package:recetas/ui/screen/place_detail/screens.dart';
import 'package:recetas/ui/screen/place_editor/screens.dart';
import 'package:recetas/ui/screen/place_return/screens.dart';
import 'package:recetas/ui/screen/places/screens.dart';
import 'package:recetas/ui/screen/price_calculator/screens.dart';
import 'package:recetas/ui/screen/product_detail/screens.dart';
import 'package:recetas/ui/screen/product_editor/screens.dart';
import 'package:recetas/ui/screen/quality_check/screens.dart';
import 'package:recetas/ui/screen/quick_purchase/screens.dart';
import 'package:recetas/ui/screen/quick_sale/screens.dart';
import 'package:recetas/ui/screen/recipe_ready/screens.dart';
import 'package:recetas/ui/screen/record_batch/screens.dart';
import 'package:recetas/ui/screen/reports/screens.dart';
import 'package:recetas/ui/screen/sale_detail/screens.dart';
import 'package:recetas/ui/screen/settings/screens.dart';
import 'package:recetas/ui/screen/settlement/screens.dart';
import 'package:recetas/ui/screen/shell/screens.dart';
import 'package:recetas/ui/screen/shopping_list/screens.dart';
import 'package:recetas/ui/screen/stock_count/screens.dart';
import 'package:recetas/ui/screen/supply_detail/screens.dart';
import 'package:recetas/ui/screen/supply_editor/screens.dart';
import 'package:recetas/ui/screen/version_detail/screens.dart';
import 'package:recetas/ui/screen/version_editor/screens.dart';
import 'package:recetas/ui/screen/welcome/screens.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:stacked/stacked_annotations.dart';

/// Configuración exclusiva del enrutador generado (`app.router.dart`).
/// El registro de dependencias vive por capas en `lib/di/`.
@StackedApp(
  routes: [
    MaterialRoute(page: WelcomeView, initial: true),
    MaterialRoute(page: ShellView),
    MaterialRoute(page: BakeSelectView),
    MaterialRoute(page: BakeIngredientsView),
    MaterialRoute(page: BakeOvenView),
    MaterialRoute(page: RecordBatchView),
    CustomRoute(
      page: OvenTimerView,
      transitionsBuilder: AppRouteTransitions.slideUp,
      durationInMilliseconds: AppAnimations.rawSheetRouteInMs,
      reverseDurationInMilliseconds: AppAnimations.rawSheetRouteOutMs,
    ),
    MaterialRoute(page: QualityCheckView),
    MaterialRoute(page: QuickSaleView),
    MaterialRoute(page: DeliverView),
    MaterialRoute(page: SettlementView),
    MaterialRoute(page: QuickPurchaseView),
    MaterialRoute(page: SettingsView),
    MaterialRoute(page: GuideHubView),
    MaterialRoute(page: NotificationPermissionView),
    MaterialRoute(page: AlertsAdviceView),
    MaterialRoute(page: ReportsView),
    MaterialRoute(page: PriceCalculatorView),
    MaterialRoute(page: ProductDetailView),
    MaterialRoute(page: VersionDetailView),
    MaterialRoute(page: VersionEditorView),
    MaterialRoute(page: CompareVersionsView),
    MaterialRoute(page: ProductEditorView),
    MaterialRoute(page: RecipeReadyView),
    MaterialRoute(page: SupplyDetailView),
    MaterialRoute(page: SupplyEditorView),
    MaterialRoute(page: ShoppingListView),
    MaterialRoute(page: StockCountView),
    MaterialRoute(page: PlacesView),
    MaterialRoute(page: PlaceEditorView),
    MaterialRoute(page: PlaceDetailView),
    MaterialRoute(page: PlaceReturnView),
    MaterialRoute(page: BatchDetailView),
    MaterialRoute(page: BatchEventsView),
    MaterialRoute(page: MixedSaleView),
    MaterialRoute(page: SaleDetailView),
    MaterialRoute(page: LossView),
    MaterialRoute(page: ComponentGalleryView),
  ],
)
class App {}
