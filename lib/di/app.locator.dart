import 'package:recetas/di/locator.dart';
import 'package:stacked_services/stacked_services.dart';

/// Registra los servicios de infraestructura de navegación y diálogos de la app.
void appLocator() {
  getIt.registerLazySingleton<NavigationService>(NavigationService.new);
  getIt.registerLazySingleton<BottomSheetService>(BottomSheetService.new);
  getIt.registerLazySingleton<SnackbarService>(SnackbarService.new);
}
