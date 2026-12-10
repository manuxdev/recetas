import 'package:recetas/domain/model/onboarding/models.dart';

/// DTO para persistir las banderas de bienvenida y datos de ejemplo.
class OnboardingDto {
  const OnboardingDto({
    required this.hasCompletedWelcome,
    required this.isSampleDataActive,
  });

  factory OnboardingDto.fromDomain(OnboardingState state) {
    return OnboardingDto(
      hasCompletedWelcome: state.hasCompletedWelcome,
      isSampleDataActive: state.isSampleDataActive,
    );
  }

  final bool hasCompletedWelcome;
  final bool isSampleDataActive;

  OnboardingState toDomain() {
    return OnboardingState(
      hasCompletedWelcome: hasCompletedWelcome,
      isSampleDataActive: isSampleDataActive,
    );
  }
}
