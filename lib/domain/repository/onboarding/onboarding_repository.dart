import 'package:recetas/domain/model/onboarding/models.dart';

/// Contrato de dominio para manejar el primer uso y la carga/limpieza de datos de muestra.
abstract class OnboardingRepository {
  OnboardingState get current;

  Stream<OnboardingState> get watch;

  Future<void> init();

  Future<void> startEmpty();

  Future<void> startWithSampleData();

  Future<void> clearSampleData();

  /// Hay datos propios del usuario en SQLite (no solo flags de onboarding).
  Future<bool> hasUserBusinessData();

  /// Hay copia de seguridad hecha antes de cargar el sample.
  Future<bool> hasPendingUserDataBackup();

  void dispose();
}
