import 'package:flutter/material.dart';
import 'package:recetas/domain/model/commerce/models.dart';
import 'package:recetas/domain/repository/commerce/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:stacked/stacked.dart';

/// Precio editable de un producto dentro de un lugar en S61.
class EditablePlaceProductPrice {
  const EditablePlaceProductPrice({
    required this.productId,
    required this.productName,
    required this.homePriceCup,
    required this.placePriceCup,
  });

  final String productId;
  final String productName;
  final int homePriceCup;
  final int placePriceCup;

  int get diffFromHomeCup => placePriceCup - homePriceCup;

  EditablePlaceProductPrice copyWith({int? placePriceCup}) {
    return EditablePlaceProductPrice(
      productId: productId,
      productName: productName,
      homePriceCup: homePriceCup,
      placePriceCup: placePriceCup ?? this.placePriceCup,
    );
  }
}

/// ViewModel de S61 (Nuevo / editar lugar) con modo de pago y precios por producto.
class PlaceEditorViewModel extends BaseViewModel with NavigatorMixin {
  PlaceEditorViewModel(this._commerceRepository);

  final CommerceRepository _commerceRepository;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  String? _editingPointId;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _nameError;
  String _iconKey = 'storefront';
  bool _paysOnDelivery = false;
  List<EditablePlaceProductPrice> _productPrices = const [];

  bool get isEditing => _editingPointId != null;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get nameError => _nameError;
  String get iconKey => _iconKey;
  bool get paysOnDelivery => _paysOnDelivery;
  List<EditablePlaceProductPrice> get productPrices => _productPrices;

  Future<void> init(String? sellingPointId) async {
    _editingPointId = sellingPointId;
    _isLoading = true;
    notifyListeners();

    final data = await _commerceRepository.getSellingPointEditData(
      sellingPointId,
    );
    final point = data.point;
    if (point != null) {
      nameController.text = point.name;
      phoneController.text = point.phone ?? '';
      _iconKey = point.iconKey;
      _paysOnDelivery = point.paysOnDelivery;
    }

    _productPrices = data.productPrices
        .map(
          (p) => EditablePlaceProductPrice(
            productId: p.productId,
            productName: p.productName,
            homePriceCup: p.homePriceCup,
            placePriceCup: p.placePriceCup,
          ),
        )
        .toList();

    _isLoading = false;
    notifyListeners();
  }

  void clearNameError() {
    if (_nameError == null) return;
    _nameError = null;
    notifyListeners();
  }

  void setIconKey(String nextIconKey) {
    if (_iconKey == nextIconKey) return;
    _iconKey = nextIconKey;
    notifyListeners();
  }

  void setPaysOnDelivery(bool next) {
    if (_paysOnDelivery == next) return;
    _paysOnDelivery = next;
    notifyListeners();
  }

  void setProductPrice(String productId, int nextPrice) {
    final safePrice = nextPrice < 0 ? 0 : nextPrice;
    _productPrices = _productPrices
        .map(
          (p) => p.productId == productId
              ? p.copyWith(placePriceCup: safePrice)
              : p,
        )
        .toList();
    notifyListeners();
  }

  Future<bool> save({required String emptyNameError}) async {
    final trimmed = nameController.text.trim();
    if (trimmed.isEmpty) {
      _nameError = emptyNameError;
      notifyListeners();
      return false;
    }

    _isSaving = true;
    notifyListeners();
    try {
      await _commerceRepository.saveSellingPoint(
        SellingPointDraft(
          id: _editingPointId,
          name: trimmed,
          iconKey: _iconKey,
          phone: phoneController.text.trim().isEmpty
              ? null
              : phoneController.text.trim(),
          paysOnDelivery: _paysOnDelivery,
          productPrices: {
            for (final p in _productPrices) p.productId: p.placePriceCup,
          },
        ),
      );
      navigationService.back();
      return true;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void close() {
    navigationService.back();
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }
}
