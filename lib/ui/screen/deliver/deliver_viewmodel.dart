import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/commerce/models.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:recetas/domain/model/settings/models.dart';
import 'package:recetas/domain/repository/commerce/repositories.dart';
import 'package:recetas/domain/repository/device/repositories.dart';
import 'package:recetas/domain/repository/settings/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de Llevar a un lugar (S63) conectado a [CommerceRepository].
class DeliverViewModel extends BaseViewModel with NavigatorMixin {
  DeliverViewModel(
    this._commerceRepository,
    this._notificationsRepository,
    this._settingsRepository,
  );

  final CommerceRepository _commerceRepository;
  final NotificationsRepository _notificationsRepository;
  final SettingsRepository _settingsRepository;

  List<SellingPointSummary> _places = const [];
  String? _selectedPlaceId;
  List<PlaceProductOption> _products = const [];
  final Map<String, int> _quantities = {};
  final Map<String, int> _unitPrices = {};

  List<SellingPointSummary> get places => _places;
  String? get selectedPlaceId => _selectedPlaceId;
  List<PlaceProductOption> get products => _products;

  SellingPointSummary? get selectedPlace {
    for (final p in _places) {
      if (p.point.id == _selectedPlaceId) return p;
    }
    return _places.isNotEmpty ? _places.first : null;
  }

  int quantityFor(String productId) => _quantities[productId] ?? 0;

  int priceFor(String productId) {
    final override = _unitPrices[productId];
    if (override != null) return override;
    for (final p in _products) {
      if (p.productId == productId) return p.placeUnitPriceCup;
    }
    return 0;
  }

  int get totalUnits =>
      _quantities.values.fold<int>(0, (sum, count) => sum + count);

  int get totalPotentialCup {
    var total = 0;
    for (final p in _products) {
      total += quantityFor(p.productId) * priceFor(p.productId);
    }
    return total;
  }

  /// Sugerencia del lugar seleccionada cuando el producto tiene inventario en casa.
  int? get availableSuggestionUnits {
    final place = selectedPlace;
    if (place == null ||
        place.suggestedProductId == null ||
        place.suggestedUnits == null) {
      return null;
    }
    for (final prod in _products) {
      if (prod.productId == place.suggestedProductId) {
        if (prod.availableAtHome <= 0) return null;
        return place.suggestedUnits! < prod.availableAtHome
            ? place.suggestedUnits!
            : prod.availableAtHome;
      }
    }
    return null;
  }

  Future<void> init({
    String? initialSellingPointId,
    String? prefillProductId,
    int? prefillUnits,
  }) async {
    _places = await runBusyFuture(
      _commerceRepository.getSellingPointsWithSummary(),
      busyObject: 'deliver_load',
    );
    if (_places.isNotEmpty) {
      final candidate = _places
          .where((p) => p.point.id == initialSellingPointId)
          .toList();
      _selectedPlaceId = candidate.isNotEmpty
          ? candidate.first.point.id
          : _places.first.point.id;
      await _loadPlaceProducts(
        _selectedPlaceId!,
        prefillProductId: prefillProductId,
        prefillUnits: prefillUnits,
      );
    }
    notifyListeners();
    // Avisa a la guía: los controles ya están montados.
    notifyGuideSegmentReady('deliver');
  }

  Future<void> selectPlace(String placeId) async {
    if (_selectedPlaceId == placeId) return;
    _selectedPlaceId = placeId;
    await _loadPlaceProducts(placeId);
    notifyListeners();
  }

  Future<void> _loadPlaceProducts(
    String placeId, {
    String? prefillProductId,
    int? prefillUnits,
  }) async {
    _products = await _commerceRepository.getPlaceProductOptions(placeId);
    _quantities.clear();
    _unitPrices.clear();
    for (final p in _products) {
      _unitPrices[p.productId] = p.placeUnitPriceCup;
      if (prefillProductId == p.productId && prefillUnits != null) {
        _quantities[p.productId] = prefillUnits.clamp(0, p.availableAtHome);
      } else {
        _quantities[p.productId] = 0;
      }
    }
  }

  void setQuantity(String productId, int next, int maxAvailable) {
    _quantities[productId] = next.clamp(0, maxAvailable);
    notifyListeners();
  }

  void setUnitPrice(String productId, int priceCup) {
    if (priceCup < 0) return;
    _unitPrices[productId] = priceCup;
    notifyListeners();
  }

  void applySuggestion() {
    final place = selectedPlace;
    final sugUnits = availableSuggestionUnits;
    if (place?.suggestedProductId == null || sugUnits == null) return;
    for (final p in _products) {
      _quantities[p.productId] = p.productId == place!.suggestedProductId
          ? sugUnits
          : 0;
    }
    notifyListeners();
  }

  Future<RecordedDeliveryResult?> confirmDelivery() async {
    final place = selectedPlace;
    if (place == null || totalUnits <= 0) return null;

    final lines = <DeliveryLineDraft>[
      for (final p in _products)
        if (quantityFor(p.productId) > 0)
          DeliveryLineDraft(
            productId: p.productId,
            units: quantityFor(p.productId),
            unitPriceCup: priceFor(p.productId),
          ),
    ];

    final result = await runBusyFuture(
      _commerceRepository.recordDelivery(
        sellingPointId: place.point.id,
        lines: lines,
      ),
      busyObject: 'deliver_save',
    );
    await _notificationsRepository.playSound(BakerySound.paperStamp);

    if (_settingsRepository.current.notificationPermission ==
        AppNotificationPermissionState.granted) {
      final isEn = _settingsRepository.current.languageCode == 'en';
      final now = DateTime.now();
      // N2: recordatorio de cobro a los 3 días si el lugar paga al cuadrar.
      if (!place.point.paysOnDelivery) {
        await _notificationsRepository.scheduleCollectionReminder(
          sellingPointId: place.point.id,
          title: isEn
              ? 'Time to settle · ${place.point.name}'
              : 'Toca cuadrar · ${place.point.name}',
          body: isEn
              ? 'You delivered $totalUnits units 3 days ago. Tap to settle.'
              : 'Hace 3 días llevaste $totalUnits u. Toca para cuadrar y cobrar.',
          fireAt: now.add(const Duration(days: 3)),
        );
      }
      // N3: aviso de frescura a los 4 días para revisar unidades sin rotar.
      await _notificationsRepository.scheduleAgingStockAlert(
        sellingPointId: place.point.id,
        title: isEn
            ? 'Check freshness · ${place.point.name}'
            : 'Revisar frescura · ${place.point.name}',
        body: isEn
            ? 'Units delivered to ${place.point.name} may be getting old.'
            : 'Revisa si quedaron unidades viejas en ${place.point.name}.',
        fireAt: now.add(const Duration(days: 4)),
      );
    }

    return result;
  }

  /// Sin lugares: alta de un punto y recarga de la pantalla.
  Future<void> openNewPlace() async {
    await navigationService.navigateToPlaceEditorView();
    await init(initialSellingPointId: _selectedPlaceId);
  }

  /// Sin stock en casa: ir a hornear y volver a cargar opciones.
  Future<void> openBakeFlow() async {
    await navigationService.navigateToBakeSelectView();
    final placeId = _selectedPlaceId;
    if (placeId != null) {
      await _loadPlaceProducts(placeId);
      notifyListeners();
    } else {
      await init();
    }
  }

  void close() {
    navigationService.back();
  }
}
