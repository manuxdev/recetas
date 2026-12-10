import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:recetas/core/core.dart';

/// Helpers de foto de producto: [photoKey] puede ser slug de muestra o ruta local.
abstract final class ProductPhoto {
  /// Verdadero si el valor parece una ruta de archivo persistida.
  static bool isFilePath(String? photoKey) {
    if (photoKey == null || photoKey.isEmpty) return false;
    return photoKey.contains('/') || photoKey.contains('\\');
  }

  /// [FileImage] si existe el archivo local; si no, `null` (usa fallback visual).
  static ImageProvider? imageFor(String? photoKey) {
    if (kIsWeb || !isFilePath(photoKey)) return null;
    final file = File(LocalMediaPath.resolve(photoKey)!);
    if (!file.existsSync()) return null;
    return FileImage(file);
  }
}
