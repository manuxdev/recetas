import 'package:recetas/data/model/onboarding/models.dart';

/// Contrato de acceso local para el estado de bienvenida y carga de ejemplo.
abstract class OnboardingDt {
  static const String completedKey = 'onboarding_completed_welcome';
  static const String sampleActiveKey = 'onboarding_sample_active';

  OnboardingDto readState();

  Future<void> writeState(OnboardingDto dto);

  Future<void> seedSampleDatabase();

  Future<void> clearDatabase();

  Future<bool> hasBusinessData();

  Future<void> backupBeforeSample();

  Future<bool> hasBackupBeforeSample();

  Future<void> restoreBackupBeforeSample();

  Future<void> deleteBackupBeforeSample();
}
