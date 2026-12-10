import 'package:recetas/core/formatters/money_format.dart';

/// Utilidades de formato para cantidades y tiempos de horno.
abstract final class QuantityFormat {
  /// Formatea una cantidad de unidades con sufijo corto, p. ej. `25 u`.
  static String units(
    int count, {
    required String unitSuffix,
    String locale = 'es',
  }) {
    return '${MoneyFormat.groupInt(count, locale: locale)} $unitSuffix';
  }

  /// Formatea un número decimal limpio hasta 2 decimales (`6`, `1,25`, `0,5`).
  static String decimal(double value, {String locale = 'es'}) {
    final sep = locale.startsWith('es') ? ',' : '.';
    final rounded = (value * 100).round() / 100.0;
    if ((rounded - rounded.roundToDouble()).abs() < 0.001) {
      return MoneyFormat.groupInt(rounded.round(), locale: locale);
    }
    var raw = rounded.toStringAsFixed(2);
    while (raw.contains('.') && (raw.endsWith('0') || raw.endsWith('.'))) {
      raw = raw.substring(0, raw.length - 1);
    }
    return raw.replaceAll('.', sep);
  }

  /// Formatea cantidad decimal con unidad (`1,25 lb` o `6 taza`).
  static String quantityWithUnit(
    double value,
    String unit, {
    String locale = 'es',
  }) {
    return '${decimal(value, locale: locale)} $unit';
  }

  /// Formatea mm:ss para temporizadores de horno, p. ej. `12:40`.
  static String mmss(Duration duration) {
    final totalSeconds = duration.isNegative ? 0 : duration.inSeconds;
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}
