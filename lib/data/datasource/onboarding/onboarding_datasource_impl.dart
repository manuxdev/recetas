import 'package:recetas/data/datasource/local/datasources.dart';
import 'package:recetas/data/datasource/onboarding/onboarding_datasource.dart';
import 'package:recetas/data/model/onboarding/models.dart';

/// Implementación de [OnboardingDt] respaldada por [LocalPreferencesDt] y [LocalDatabaseDt].
class OnboardingImplDt implements OnboardingDt {
  OnboardingImplDt(this._prefs, this._database);

  final LocalPreferencesDt _prefs;
  final LocalDatabaseDt _database;

  @override
  OnboardingDto readState() {
    return OnboardingDto(
      hasCompletedWelcome: _prefs.getBool(OnboardingDt.completedKey) ?? false,
      isSampleDataActive: _prefs.getBool(OnboardingDt.sampleActiveKey) ?? false,
    );
  }

  @override
  Future<void> writeState(OnboardingDto dto) async {
    await _prefs.setBool(OnboardingDt.completedKey, dto.hasCompletedWelcome);
    await _prefs.setBool(OnboardingDt.sampleActiveKey, dto.isSampleDataActive);
  }

  @override
  Future<void> seedSampleDatabase() => SampleDataSeeder.seed(_database);

  @override
  Future<void> clearDatabase() => _database.clearAllData();

  @override
  Future<bool> hasBusinessData() => _database.hasBusinessData();

  @override
  Future<void> backupBeforeSample() => _database.backupBeforeSample();

  @override
  Future<bool> hasBackupBeforeSample() => _database.hasBackupBeforeSample();

  @override
  Future<void> restoreBackupBeforeSample() =>
      _database.restoreBackupBeforeSample();

  @override
  Future<void> deleteBackupBeforeSample() =>
      _database.deleteBackupBeforeSample();
}
