/// Reglas de formato de dinero para CUP y USD en español e inglés.
///
/// Convenciones del sistema de diseño:
/// - CUP no lleva decimales; los miles usan `.` en español (`2.500 CUP`) y `,`
///   en inglés (`2,500 CUP`).
/// - Los negativos SIEMPRE usan el signo menos real `−` (U+2212), nunca `-`.
/// - Los positivos con signo SIEMPRE llevan `+`.
/// - USD es secundario, con prefijo `≈`, dos decimales con `,` en español
///   (`≈ 2,55 USD`) y `.` en inglés (`≈ 2.55 USD`).
abstract final class MoneyFormat {
  static const String minusSign = '\u2212'; // −
  static const String plusSign = '+';
  static const String approxSign = '\u2248'; // ≈

  static bool _isSpanish(String localeCode) =>
      localeCode.toLowerCase().startsWith('es');

  static String _thousandsSep(String localeCode) =>
      _isSpanish(localeCode) ? '.' : ',';

  static String _decimalSep(String localeCode) =>
      _isSpanish(localeCode) ? ',' : '.';

  /// Agrupa dígitos enteros de a 3 usando el separador del idioma.
  /// Siempre agrupa números de 4 dígitos (`2.500`, nunca `2500`).
  static String groupInt(int value, {String locale = 'es'}) {
    final absDigits = value.abs().toString();
    final sep = _thousandsSep(locale);
    final buffer = StringBuffer();
    final len = absDigits.length;
    for (var i = 0; i < len; i++) {
      if (i > 0 && (len - i) % 3 == 0) {
        buffer.write(sep);
      }
      buffer.write(absDigits[i]);
    }
    return buffer.toString();
  }

  /// Monto entero en CUP sin signo `+`, p. ej. `2.500 CUP` (es) / `2,500 CUP` (en).
  static String cup(int amount, {String locale = 'es'}) {
    final prefix = amount < 0 ? minusSign : '';
    return '$prefix${groupInt(amount, locale: locale)} CUP';
  }

  /// Número entero con signo sin moneda, p. ej. `+1.420` o `−1.200`.
  static String signedNumber(int amount, {String locale = 'es'}) {
    final sign = amount < 0 ? minusSign : plusSign;
    return '$sign${groupInt(amount, locale: locale)}';
  }

  /// Monto entero en CUP con signo, p. ej. `+1.420 CUP` o `−1.200 CUP`.
  static String signedCup(int amount, {String locale = 'es'}) {
    return '${signedNumber(amount, locale: locale)} CUP';
  }

  /// Aproximación secundaria en USD desde CUP y una tasa de cambio,
  /// p. ej. `≈ 2,55 USD` (es) / `≈ 2.55 USD` (en).
  static String approxUsd(
    num amountCup, {
    required num rate,
    String locale = 'es',
    bool signed = false,
  }) {
    final safeRate = rate <= 0 ? 1 : rate;
    final usdValue = amountCup / safeRate;
    final absFixed = usdValue.abs().toStringAsFixed(2);
    final parts = absFixed.split('.');
    final whole = groupInt(int.parse(parts[0]), locale: locale);
    final frac = parts[1];
    final dec = _decimalSep(locale);
    final sign = signed
        ? (amountCup < 0 ? minusSign : plusSign)
        : (amountCup < 0 ? minusSign : '');
    return '$approxSign $sign$whole$dec$frac USD';
  }

  /// Costo por unidad, p. ej. `38 CUP c/u` (es) o `38 CUP ea.` (en).
  static String cupPerUnit(
    int unitCost, {
    required String perUnitSuffix,
    String locale = 'es',
  }) {
    return '${cup(unitCost, locale: locale)} $perUnitSuffix';
  }
}
