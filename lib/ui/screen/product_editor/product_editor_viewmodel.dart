import 'package:recetas/app/app.router.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:recetas/domain/repository/catalog/repositories.dart';
import 'package:recetas/domain/repository/device/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/widgets/loading/loading.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de S45 Nuevo o editar producto.
class ProductEditorViewModel extends BaseViewModel with NavigatorMixin {
  ProductEditorViewModel(this._catalogRepository, this._mediaRepository);

  final CatalogRepository _catalogRepository;
  final MediaRepository _mediaRepository;

  String? _productId;
  String _name = '';
  String _unitName = 'unidad';
  int _shelfLifeDays = 5;
  int _defaultPriceCup = 50;

  /// Slug de muestra o ruta local de foto (columna `photo_key`).
  String? _photoKey;
  bool _hasLoaded = false;
  AppSaveStatus _saveStatus = AppSaveStatus.idle;

  bool get isEditing => _productId != null;
  String get name => _name;
  String get unitName => _unitName;
  int get shelfLifeDays => _shelfLifeDays;
  int get defaultPriceCup => _defaultPriceCup;
  String? get photoKey => _photoKey;
  bool get hasPhoto => _photoKey != null && _photoKey!.isNotEmpty;
  bool get hasLoaded => _hasLoaded;
  AppSaveStatus get saveStatus => _saveStatus;
  bool get canSubmit => _name.trim().isNotEmpty;

  Future<void> init({String? productId}) async {
    _productId = productId;
    if (productId == null) {
      _hasLoaded = true;
      notifyListeners();
      return;
    }

    final existing = await runBusyFuture(
      _catalogRepository.getProductById(productId),
    );
    if (existing != null) {
      _name = existing.name;
      // "pan"/"panqué" eran nombres de producto usados como unidad; se unifican.
      _unitName = _normalizeUnitName(existing.unitName);
      _shelfLifeDays = existing.shelfLifeDays;
      _defaultPriceCup = existing.defaultPriceCup;
      _photoKey = existing.photoKey;
    }
    _hasLoaded = true;
    notifyListeners();
  }

  Future<PhotoCaptureStatus> capturePhoto(PhotoCaptureSource source) async {
    final result = await _mediaRepository.capturePhoto(source);
    if (result.status == PhotoCaptureStatus.success &&
        result.filePath != null) {
      final previous = _photoKey;
      _photoKey = result.filePath;
      notifyListeners();
      // Borra la foto anterior solo si era un archivo local nuestro.
      if (previous != null &&
          previous != result.filePath &&
          ProductPhoto.isFilePath(previous)) {
        await _mediaRepository.deleteLocalFile(previous);
      }
    }
    return result.status;
  }

  Future<void> removePhoto() async {
    final prev = _photoKey;
    _photoKey = null;
    notifyListeners();
    if (ProductPhoto.isFilePath(prev)) {
      await _mediaRepository.deleteLocalFile(prev);
    }
  }

  void setName(String value) {
    _name = value;
    _saveStatus = AppSaveStatus.idle;
    notifyListeners();
  }

  void setUnitName(String value) {
    _unitName = value;
    notifyListeners();
  }

  void setShelfLifeDays(int days) {
    _shelfLifeDays = days.clamp(1, 60);
    notifyListeners();
  }

  void setDefaultPriceCup(int cup) {
    _defaultPriceCup = cup.clamp(0, 999999);
    notifyListeners();
  }

  Future<void> submit() async {
    if (!canSubmit) return;
    _saveStatus = AppSaveStatus.saving;
    notifyListeners();
    try {
      final saved = await _catalogRepository.saveProduct(
        ProductDraft(
          id: _productId,
          name: _name.trim(),
          photoKey: _photoKey,
          unitName: _unitName,
          shelfLifeDays: _shelfLifeDays,
          defaultPriceCup: _defaultPriceCup,
        ),
      );
      _saveStatus = AppSaveStatus.done;
      notifyListeners();
      if (isEditing) {
        navigationService.back();
      } else {
        await navigationService.replaceWithVersionEditorView(
          productId: saved.id,
          isInitialVersion: true,
        );
      }
    } catch (_) {
      _saveStatus = AppSaveStatus.error;
      notifyListeners();
    }
  }

  void goBack() => navigationService.back();

  /// Unidades válidas de venta; lo demás (p. ej. legado `pan`) pasa a `unidad`.
  static const _allowedUnits = {'unidad', 'rebanada', 'paquete'};

  static String _normalizeUnitName(String raw) {
    final trimmed = raw.trim().toLowerCase();
    if (_allowedUnits.contains(trimmed)) return trimmed;
    return 'unidad';
  }
}
