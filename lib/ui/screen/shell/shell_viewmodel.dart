import 'dart:async';

import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/onboarding/models.dart';
import 'package:recetas/domain/repository/batch/repositories.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/onboarding/repositories.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:stacked/stacked.dart';

/// Mantiene la pestaña activa y los contadores de badge en la barra 2c (Tandas e Insumos).
class ShellViewModel extends IndexTrackingViewModel {
  ShellViewModel(
    this._batchRepository,
    this._catalogRepository,
    this._onboardingRepository,
  ) {
    _batchSub = _batchRepository.watchChanges.listen((_) => _refreshBadges());
    _catalogSub = _catalogRepository.watchChanges.listen(
      (_) => _refreshBadges(),
    );
    _onboardingSub = _onboardingRepository.watch.listen(
      (_) => _refreshBadges(),
    );
    _shellBridge = getIt<GuideShellBridge>();
    _onGuideTabRequest = setIndex;
    _shellBridge.attach(_onGuideTabRequest);
  }

  final BatchRepository _batchRepository;
  final CatalogRepository _catalogRepository;
  final OnboardingRepository _onboardingRepository;
  late final GuideShellBridge _shellBridge;
  late final void Function(int index) _onGuideTabRequest;

  StreamSubscription<void>? _batchSub;
  StreamSubscription<void>? _catalogSub;
  StreamSubscription<OnboardingState>? _onboardingSub;

  int _previousIndex = 0;
  int _batchesBadgeCount = 0;
  int _suppliesBadgeCount = 0;

  int get previousIndex => _previousIndex;
  int get batchesBadgeCount => _batchesBadgeCount;
  int get suppliesBadgeCount => _suppliesBadgeCount;

  /// Dirección de deslizamiento: +1 hacia la derecha, -1 hacia la izquierda.
  int get slideDirection => currentIndex >= _previousIndex ? 1 : -1;

  Future<void> init() => _refreshBadges();

  Future<void> _refreshBadges() async {
    final nextBatches = await _batchRepository.getActionableCount();
    final supplies = await _catalogRepository.getAllSupplies();
    final nextLowSupplies = supplies.where((s) => s.isLowStock).length;
    if (_batchesBadgeCount != nextBatches ||
        _suppliesBadgeCount != nextLowSupplies) {
      _batchesBadgeCount = nextBatches;
      _suppliesBadgeCount = nextLowSupplies;
      notifyListeners();
    }
  }

  @override
  void setIndex(int value) {
    if (value == currentIndex) return;
    _previousIndex = currentIndex;
    super.setIndex(value);
  }

  @override
  void dispose() {
    _shellBridge.detach(_onGuideTabRequest);
    _batchSub?.cancel();
    _catalogSub?.cancel();
    _onboardingSub?.cancel();
    super.dispose();
  }
}
