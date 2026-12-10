/// Rutas de archivos propios (fotos y notas de voz) bajo Documents.
///
/// En iOS la ruta absoluta del contenedor cambia al reinstalar o actualizar,
/// así que toda ruta guardada se reubica en la carpeta Documents actual.
abstract final class LocalMediaPath {
  static const String folder = 'recetas_media';
  static const String _marker = '/$folder/';

  static String? _documentsDir;

  /// Se llama una vez al iniciar, con la carpeta Documents vigente.
  static void configure(String documentsDir) {
    _documentsDir = documentsDir;
  }

  /// Ruta válida hoy para [path]; si no es de `recetas_media`, la deja igual.
  static String? resolve(String? path) {
    if (path == null || path.isEmpty) return null;
    final docs = _documentsDir;
    final index = path.lastIndexOf(_marker);
    if (docs == null || index < 0) return path;
    return '$docs$_marker${path.substring(index + _marker.length)}';
  }
}
