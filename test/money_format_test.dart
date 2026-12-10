import 'package:flutter_test/flutter_test.dart';
import 'package:recetas/core/core.dart';

void main() {
  group('MoneyFormat (Español)', () {
    test('formatea CUP con separador de miles de punto y sin decimales', () {
      expect(MoneyFormat.cup(2500, locale: 'es'), '2.500 CUP');
      expect(MoneyFormat.cup(38, locale: 'es'), '38 CUP');
      expect(MoneyFormat.cup(1250000, locale: 'es'), '1.250.000 CUP');
    });

    test('formatea números con signo usando menos real U+2212 y más', () {
      final neg = MoneyFormat.signedNumber(-1200, locale: 'es');
      expect(neg, '\u22121.200');
      expect(neg.startsWith('-'), isFalse);

      expect(MoneyFormat.signedNumber(1420, locale: 'es'), '+1.420');
      expect(MoneyFormat.signedCup(-1200, locale: 'es'), '\u22121.200 CUP');
    });

    test('formatea USD aproximado con coma decimal', () {
      expect(
        MoneyFormat.approxUsd(2500, rate: 980, locale: 'es'),
        '≈ 2,55 USD',
      );
      expect(
        MoneyFormat.approxUsd(4850, rate: 980, locale: 'es', signed: true),
        '≈ +4,95 USD',
      );
      expect(
        MoneyFormat.approxUsd(-1200, rate: 980, locale: 'es', signed: true),
        '≈ \u22121,22 USD',
      );
    });

    test('formatea costo unitario con sufijo c/u', () {
      expect(
        MoneyFormat.cupPerUnit(38, perUnitSuffix: 'c/u', locale: 'es'),
        '38 CUP c/u',
      );
    });
  });

  group('MoneyFormat (Inglés)', () {
    test('formatea CUP con separador de miles de coma', () {
      expect(MoneyFormat.cup(2500, locale: 'en'), '2,500 CUP');
      expect(MoneyFormat.signedNumber(-1200, locale: 'en'), '\u22121,200');
    });

    test('formatea USD aproximado con punto decimal', () {
      expect(
        MoneyFormat.approxUsd(2500, rate: 980, locale: 'en'),
        '≈ 2.55 USD',
      );
    });
  });
}
