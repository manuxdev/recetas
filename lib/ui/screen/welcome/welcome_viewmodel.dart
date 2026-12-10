import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/settings/models.dart';
import 'package:recetas/domain/repository/onboarding/repositories.dart';
import 'package:recetas/domain/repository/settings/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de la pantalla inicial de bienvenida (S01).
class WelcomeViewModel extends BaseViewModel with NavigatorMixin {
  WelcomeViewModel(
    this._onboardingRepository,
    this._settingsRepository,
    this._guideCoordinator,
  );

  final OnboardingRepository _onboardingRepository;
  final SettingsRepository _settingsRepository;
  final GuideCoordinator _guideCoordinator;

  /// Marca el primer arranque como hecho y entra al shell con datos limpios.
  /// Si la bienvenida ya se completó, solo navega (no borra datos).
  Future<void> startEmpty() async {
    if (!_onboardingRepository.current.hasCompletedWelcome) {
      await runBusyFuture(_onboardingRepository.startEmpty());
    }
    // S04 sobre Welcome, antes de vaciar el stack.
    await _promptNotificationsIfNeeded();
    await navigationService.clearStackAndShow(Routes.shellView);
  }

  /// Carga datos de ejemplo, pide avisos si hace falta, entra al Shell y guía.
  Future<void> seeHowItWorks() async {
    setBusy(true);
    try {
      await _guideCoordinator.startOnboardingTour();
    } finally {
      setBusy(false);
    }
  }

  /// Tras completar la guía: limpia el ejemplo y entra al Shell vacío.
  Future<void> startAfterGuide() =>
      runBusyFuture(_guideCoordinator.finishOnboardingWelcome());

  /// Primera vez: pantalla S04 antes del diálogo del sistema.
  Future<void> _promptNotificationsIfNeeded() async {
    if (_settingsRepository.current.notificationPermission !=
        AppNotificationPermissionState.unasked) {
      return;
    }
    await navigationService.navigateToNotificationPermissionView(
      autoContinue: true,
    );
  }
}
