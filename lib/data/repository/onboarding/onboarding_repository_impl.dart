import 'dart:async';

import 'package:recetas/data/datasource/onboarding/datasources.dart';
import 'package:recetas/data/model/onboarding/models.dart';
import 'package:recetas/domain/model/onboarding/models.dart';
import 'package:recetas/domain/repository/onboarding/repositories.dart';

/// Implementación del repositorio de bienvenida y datos de muestra.
class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl(this._datasource);

  final OnboardingDt _datasource;

  // Broadcast síncrono para que el árbol de navegación reaccione en el mismo turno.
  final StreamController<OnboardingState> _controller =
      StreamController<OnboardingState>.broadcast(sync: true);

  OnboardingState _current = const OnboardingState(
    hasCompletedWelcome: false,
    isSampleDataActive: false,
  );

  @override
  OnboardingState get current => _current;

  @override
  Stream<OnboardingState> get watch => _controller.stream;

  @override
  Future<void> init() async {
    _current = _datasource.readState().toDomain();
    _emit();
  }

  @override
  Future<void> startEmpty() async {
    await _datasource.deleteBackupBeforeSample();
    await _datasource.clearDatabase();
    _current = const OnboardingState(
      hasCompletedWelcome: true,
      isSampleDataActive: false,
    );
    await _datasource.writeState(OnboardingDto.fromDomain(_current));
    _emit();
  }

  @override
  Future<void> startWithSampleData() async {
    // Protege datos reales: backup solo la primera vez que se activa el sample.
    if (!_current.isSampleDataActive) {
      if (await _datasource.hasBusinessData()) {
        await _datasource.backupBeforeSample();
      } else {
        await _datasource.deleteBackupBeforeSample();
      }
    }
    await _datasource.seedSampleDatabase();
    _current = const OnboardingState(
      hasCompletedWelcome: true,
      isSampleDataActive: true,
    );
    await _datasource.writeState(OnboardingDto.fromDomain(_current));
    _emit();
  }

  @override
  Future<void> clearSampleData() async {
    if (await _datasource.hasBackupBeforeSample()) {
      await _datasource.restoreBackupBeforeSample();
    } else {
      await _datasource.clearDatabase();
    }
    _current = _current.copyWith(isSampleDataActive: false);
    await _datasource.writeState(OnboardingDto.fromDomain(_current));
    _emit();
  }

  @override
  Future<bool> hasUserBusinessData() => _datasource.hasBusinessData();

  @override
  Future<bool> hasPendingUserDataBackup() =>
      _datasource.hasBackupBeforeSample();

  void _emit() {
    if (!_controller.isClosed) {
      _controller.add(_current);
    }
  }

  @override
  void dispose() {
    _controller.close();
  }
}
