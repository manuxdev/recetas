import 'package:recetas/app/app_viewmodel.dart';
import 'package:recetas/di/locator.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/commerce/repositories.dart';
import 'package:recetas/domain/repository/dashboard/repositories.dart';
import 'package:recetas/domain/repository/device/repositories.dart';
import 'package:recetas/domain/repository/onboarding/repositories.dart';
import 'package:recetas/domain/repository/settings/repositories.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:recetas/ui/screen/alerts_advice/screens.dart';
import 'package:recetas/ui/screen/bake_ingredients/screens.dart';
import 'package:recetas/ui/screen/bake_oven/screens.dart';
import 'package:recetas/ui/screen/bake_select/screens.dart';
import 'package:recetas/ui/screen/batch_detail/screens.dart';
import 'package:recetas/ui/screen/batch_events/screens.dart';
import 'package:recetas/ui/screen/batches/screens.dart';
import 'package:recetas/ui/screen/compare_versions/screens.dart';
import 'package:recetas/ui/screen/component_gallery/screens.dart';
import 'package:recetas/ui/screen/deliver/screens.dart';
import 'package:recetas/ui/screen/guide_hub/screens.dart';
import 'package:recetas/ui/screen/home/screens.dart';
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
import 'package:recetas/ui/screen/recipes/screens.dart';
import 'package:recetas/ui/screen/record_batch/screens.dart';
import 'package:recetas/ui/screen/reports/screens.dart';
import 'package:recetas/ui/screen/sale_detail/screens.dart';
import 'package:recetas/ui/screen/sales/screens.dart';
import 'package:recetas/ui/screen/settings/screens.dart';
import 'package:recetas/ui/screen/settlement/screens.dart';
import 'package:recetas/ui/screen/shell/screens.dart';
import 'package:recetas/ui/screen/shopping_list/screens.dart';
import 'package:recetas/ui/screen/stock_count/screens.dart';
import 'package:recetas/ui/screen/supplies/screens.dart';
import 'package:recetas/ui/screen/supply_detail/screens.dart';
import 'package:recetas/ui/screen/supply_editor/screens.dart';
import 'package:recetas/ui/screen/version_detail/screens.dart';
import 'package:recetas/ui/screen/version_editor/screens.dart';
import 'package:recetas/ui/screen/welcome/screens.dart';
import 'package:stacked_services/stacked_services.dart';

/// Registra todos los ViewModels (pantallas y componentes MVVM) como factories.
void viewLocator() {
  getIt.registerLazySingleton<GuideShellBridge>(GuideShellBridge.new);
  getIt.registerLazySingleton<GuideCoordinator>(
    () => GuideCoordinator(
      getIt<NavigationService>(),
      getIt<OnboardingRepository>(),
      getIt<CatalogRepository>(),
      getIt<GuideShellBridge>(),
    ),
  );
  // Eager: ShowcaseView debe registrarse antes del primer frame de Home.
  getIt<GuideCoordinator>();
  getIt.registerFactory<AppViewModel>(
    () => AppViewModel(
      getIt<SettingsRepository>(),
      getIt<OnboardingRepository>(),
      getIt<NotificationsRepository>(),
      getIt<BatchRepository>(),
    ),
  );
  getIt.registerFactory<WelcomeViewModel>(
    () => WelcomeViewModel(
      getIt<OnboardingRepository>(),
      getIt<SettingsRepository>(),
      getIt<GuideCoordinator>(),
    ),
  );
  getIt.registerFactory<GuideHubViewModel>(
    () => GuideHubViewModel(
      getIt<OnboardingRepository>(),
      getIt<GuideCoordinator>(),
    ),
  );
  getIt.registerFactory<ShellViewModel>(
    () => ShellViewModel(
      getIt<BatchRepository>(),
      getIt<CatalogRepository>(),
      getIt<OnboardingRepository>(),
    ),
  );
  getIt.registerFactory<HomeViewModel>(
    () => HomeViewModel(
      getIt<DashboardRepository>(),
      getIt<BatchRepository>(),
      getIt<CommerceRepository>(),
      getIt<CatalogRepository>(),
      getIt<OnboardingRepository>(),
      getIt<SettingsRepository>(),
    ),
  );
  getIt.registerFactory<BatchesViewModel>(
    () => BatchesViewModel(
      getIt<BatchRepository>(),
      getIt<CommerceRepository>(),
      getIt<OnboardingRepository>(),
    ),
  );
  getIt.registerFactory<BakeSelectViewModel>(
    () => BakeSelectViewModel(getIt<CatalogRepository>()),
  );
  getIt.registerFactory<BakeIngredientsViewModel>(
    () => BakeIngredientsViewModel(getIt<CatalogRepository>()),
  );
  getIt.registerFactory<BakeOvenViewModel>(
    () => BakeOvenViewModel(
      getIt<BatchRepository>(),
      getIt<CatalogRepository>(),
      getIt<SettingsRepository>(),
      getIt<NotificationsRepository>(),
    ),
  );
  getIt.registerFactory<RecordBatchViewModel>(
    () => RecordBatchViewModel(
      getIt<BatchRepository>(),
      getIt<CatalogRepository>(),
      getIt<NotificationsRepository>(),
    ),
  );
  getIt.registerFactory<OvenTimerViewModel>(
    () => OvenTimerViewModel(
      getIt<BatchRepository>(),
      getIt<NotificationsRepository>(),
      getIt<SettingsRepository>(),
    ),
  );
  getIt.registerFactory<QualityCheckViewModel>(
    () => QualityCheckViewModel(
      getIt<BatchRepository>(),
      getIt<CatalogRepository>(),
      getIt<MediaRepository>(),
      getIt<NotificationsRepository>(),
    ),
  );
  getIt.registerFactory<SalesViewModel>(
    () => SalesViewModel(
      getIt<CommerceRepository>(),
      getIt<BatchRepository>(),
      getIt<OnboardingRepository>(),
    ),
  );
  getIt.registerFactory<RecipesViewModel>(
    () => RecipesViewModel(
      getIt<CatalogRepository>(),
      getIt<OnboardingRepository>(),
    ),
  );
  getIt.registerFactory<SuppliesViewModel>(
    () => SuppliesViewModel(
      getIt<CatalogRepository>(),
      getIt<BatchRepository>(),
      getIt<OnboardingRepository>(),
    ),
  );
  getIt.registerFactory<QuickSaleViewModel>(
    () => QuickSaleViewModel(
      getIt<CatalogRepository>(),
      getIt<CommerceRepository>(),
      getIt<BatchRepository>(),
      getIt<NotificationsRepository>(),
    ),
  );
  getIt.registerFactory<DeliverViewModel>(
    () => DeliverViewModel(
      getIt<CommerceRepository>(),
      getIt<NotificationsRepository>(),
      getIt<SettingsRepository>(),
    ),
  );
  getIt.registerFactory<SettlementViewModel>(
    () => SettlementViewModel(
      getIt<CommerceRepository>(),
      getIt<NotificationsRepository>(),
    ),
  );
  getIt.registerFactory<QuickPurchaseViewModel>(
    () => QuickPurchaseViewModel(
      getIt<CatalogRepository>(),
      getIt<NotificationsRepository>(),
    ),
  );
  getIt.registerFactory<ComponentGalleryViewModel>(
    () => ComponentGalleryViewModel(getIt<SettingsRepository>()),
  );
  getIt.registerFactory<SettingsViewModel>(
    () => SettingsViewModel(
      getIt<SettingsRepository>(),
      getIt<CatalogRepository>(),
      getIt<OnboardingRepository>(),
    ),
  );
  getIt.registerFactory<NotificationPermissionViewModel>(
    () => NotificationPermissionViewModel(
      getIt<SettingsRepository>(),
      getIt<NotificationsRepository>(),
    ),
  );
  getIt.registerFactory<AlertsAdviceViewModel>(
    () => AlertsAdviceViewModel(
      getIt<DashboardRepository>(),
      getIt<BatchRepository>(),
      getIt<CommerceRepository>(),
      getIt<CatalogRepository>(),
    ),
  );
  getIt.registerFactory<ReportsViewModel>(
    () => ReportsViewModel(
      getIt<DashboardRepository>(),
      getIt<BatchRepository>(),
      getIt<CommerceRepository>(),
      getIt<CatalogRepository>(),
    ),
  );
  getIt.registerFactory<PriceCalculatorViewModel>(
    () => PriceCalculatorViewModel(getIt<CatalogRepository>()),
  );
  getIt.registerFactory<ProductDetailViewModel>(
    () => ProductDetailViewModel(getIt<CatalogRepository>()),
  );
  getIt.registerFactory<VersionDetailViewModel>(
    () => VersionDetailViewModel(getIt<CatalogRepository>()),
  );
  getIt.registerFactory<VersionEditorViewModel>(
    () => VersionEditorViewModel(getIt<CatalogRepository>()),
  );
  getIt.registerFactory<CompareVersionsViewModel>(
    () => CompareVersionsViewModel(getIt<CatalogRepository>()),
  );
  getIt.registerFactory<ProductEditorViewModel>(
    () => ProductEditorViewModel(
      getIt<CatalogRepository>(),
      getIt<MediaRepository>(),
    ),
  );
  getIt.registerFactory<RecipeReadyViewModel>(
    () => RecipeReadyViewModel(
      getIt<CatalogRepository>(),
      getIt<NotificationsRepository>(),
    ),
  );
  getIt.registerFactory<SupplyDetailViewModel>(
    () => SupplyDetailViewModel(getIt<CatalogRepository>()),
  );
  getIt.registerFactory<SupplyEditorViewModel>(
    () => SupplyEditorViewModel(getIt<CatalogRepository>()),
  );
  getIt.registerFactory<ShoppingListViewModel>(
    () => ShoppingListViewModel(
      getIt<CatalogRepository>(),
      getIt<NotificationsRepository>(),
    ),
  );
  getIt.registerFactory<StockCountViewModel>(
    () => StockCountViewModel(
      getIt<CatalogRepository>(),
      getIt<NotificationsRepository>(),
      getIt<SettingsRepository>(),
    ),
  );
  getIt.registerFactory<PlacesViewModel>(
    () => PlacesViewModel(
      getIt<CommerceRepository>(),
      getIt<BatchRepository>(),
      getIt<OnboardingRepository>(),
    ),
  );
  getIt.registerFactory<PlaceEditorViewModel>(
    () => PlaceEditorViewModel(getIt<CommerceRepository>()),
  );
  getIt.registerFactory<PlaceDetailViewModel>(
    () => PlaceDetailViewModel(
      getIt<CommerceRepository>(),
      getIt<BatchRepository>(),
    ),
  );
  getIt.registerFactory<PlaceReturnViewModel>(
    () => PlaceReturnViewModel(getIt<CommerceRepository>()),
  );
  getIt.registerFactory<BatchDetailViewModel>(
    () => BatchDetailViewModel(
      getIt<BatchRepository>(),
      getIt<CommerceRepository>(),
      getIt<MediaRepository>(),
    ),
  );
  getIt.registerFactory<BatchEventsViewModel>(
    () => BatchEventsViewModel(
      getIt<BatchRepository>(),
      getIt<CatalogRepository>(),
      getIt<NotificationsRepository>(),
      getIt<SettingsRepository>(),
    ),
  );
  getIt.registerFactory<MixedSaleViewModel>(
    () => MixedSaleViewModel(
      getIt<CatalogRepository>(),
      getIt<CommerceRepository>(),
      getIt<BatchRepository>(),
      getIt<NotificationsRepository>(),
    ),
  );
  getIt.registerFactory<SaleDetailViewModel>(
    () => SaleDetailViewModel(getIt<CommerceRepository>()),
  );
  getIt.registerFactory<LossViewModel>(
    () => LossViewModel(
      getIt<CommerceRepository>(),
      getIt<NotificationsRepository>(),
    ),
  );
}
