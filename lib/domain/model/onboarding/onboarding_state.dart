/// Estado del flujo inicial de bienvenida y modo de datos de ejemplo.
class OnboardingState {
  const OnboardingState({
    required this.hasCompletedWelcome,
    required this.isSampleDataActive,
  });

  final bool hasCompletedWelcome;
  final bool isSampleDataActive;

  OnboardingState copyWith({
    bool? hasCompletedWelcome,
    bool? isSampleDataActive,
  }) {
    return OnboardingState(
      hasCompletedWelcome: hasCompletedWelcome ?? this.hasCompletedWelcome,
      isSampleDataActive: isSampleDataActive ?? this.isSampleDataActive,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OnboardingState &&
        other.hasCompletedWelcome == hasCompletedWelcome &&
        other.isSampleDataActive == isSampleDataActive;
  }

  @override
  int get hashCode => Object.hash(hasCompletedWelcome, isSampleDataActive);
}
