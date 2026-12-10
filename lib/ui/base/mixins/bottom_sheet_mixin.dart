import 'package:recetas/di/di.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

/// Provee acceso estándar al servicio de bottom sheets de Stacked en ViewModels.
mixin BottomSheetMixin on BaseViewModel {
  BottomSheetService get bottomSheetService => getIt<BottomSheetService>();
}
