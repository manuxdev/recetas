import 'dart:async';

import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/model/onboarding/models.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/onboarding/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de S40 Recetas conectado en vivo a [CatalogRepository].
class RecipesViewModel extends BaseViewModel with NavigatorMixin {
  RecipesViewModel(this._catalogRepository, this._onboardingRepository) {
    _catalogSub = _catalogRepository.watchChanges.listen(
      (_) => unawaited(load()),
    );
    _onboardingSub = _onboardingRepository.watch.listen(
      (_) => unawaited(load()),
    );
  }

  final CatalogRepository _catalogRepository;
  final OnboardingRepository _onboardingRepository;

  StreamSubscription<void>? _catalogSub;
  StreamSubscription<OnboardingState>? _onboardingSub;

  List<RecipeBookItem> _items = const [];
  bool _hasLoaded = false;
  bool _hasError = false;

  List<RecipeBookItem> get items => _items;
  bool get hasLoaded => _hasLoaded;
  @override
  bool get hasError => _hasError;

  Future<void> init() => load();

  Future<void> load() async {
    _hasError = false;
    try {
      _items = await runBusyFuture(_catalogRepository.getRecipeBook());
      _hasLoaded = true;
      notifyListeners();
      notifyGuideSegmentReady('recipes_tab');
    } catch (_) {
      _hasError = true;
      notifyListeners();
    }
  }

  void openPriceCalculator() {
    navigationService.navigateToPriceCalculatorView();
  }

  void openProductDetail(RecipeBookItem item) {
    navigationService.navigateToProductDetailView(productId: item.product.id);
  }

  void openNewProduct() {
    navigationService.navigateToProductEditorView();
  }

  @override
  void dispose() {
    _catalogSub?.cancel();
    _onboardingSub?.cancel();
    super.dispose();
  }
}
