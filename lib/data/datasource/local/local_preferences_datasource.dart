/// Contrato de almacenamiento clave-valor local.
/// Ninguna capa fuera de `data/datasource/` debe usar `SharedPreferences` directo.
abstract class LocalPreferencesDt {
  String? getString(String key);

  Future<void> setString(String key, String value);

  int? getInt(String key);

  Future<void> setInt(String key, int value);

  bool? getBool(String key);

  Future<void> setBool(String key, bool value);

  Future<void> remove(String key);
}
