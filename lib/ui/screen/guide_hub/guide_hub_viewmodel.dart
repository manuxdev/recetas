import 'package:recetas/domain/repository/onboarding/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:stacked/stacked.dart';

/// ViewModel del hub de la Guía (listado de flujos).
class GuideHubViewModel extends BaseViewModel with NavigatorMixin {
  GuideHubViewModel(this._onboardingRepository, this._guideCoordinator);

  final OnboardingRepository _onboardingRepository;
  final GuideCoordinator _guideCoordinator;

  bool get isSampleDataActive =>
      _onboardingRepository.current.isSampleDataActive;

  /// Arranca el tour del [flow]; [loadSample] solo aplica si la app está vacía.
  Future<void> startFlowGuide({
    required GuideFlow flow,
    required bool loadSample,
  }) {
    return runBusyFuture(
      _guideCoordinator.startFlowFromHub(
        flow: flow,
        loadSampleIfNeeded: loadSample,
      ),
    );
  }

  Future<bool> hasUserBusinessData() =>
      _onboardingRepository.hasUserBusinessData();
}
