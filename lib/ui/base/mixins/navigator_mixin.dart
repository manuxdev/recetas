import 'package:recetas/di/di.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

/// Provee acceso estándar al servicio de navegación de Stacked en ViewModels.
mixin NavigatorMixin on BaseViewModel {
  NavigationService get navigationService => getIt<NavigationService>();
}
