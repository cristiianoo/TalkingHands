import 'package:flutter_test/flutter_test.dart';
import 'package:talking_hands/data/content/normalize.dart';

void main() {
  group('normalizeForSearch', () {
    final cases = {
      'Mãe': 'mae',
      'MÃE': 'mae',
      'Açúcar': 'acucar',
      'Avó': 'avo',
      'Avô': 'avo',
      'pão-de-ló': 'pao de lo',
      '  Bom   Dia!  ': 'bom dia',
      'Segunda-feira': 'segunda feira',
      '«Olá»': 'ola',
      'Até amanhã — já!': 'ate amanha ja',
      '10': '10',
      '': '',
      '   ': '',
      '?!': '',
    };
    for (final MapEntry(key: input, value: expected) in cases.entries) {
      test('"$input" → "$expected"', () {
        expect(normalizeForSearch(input), expected);
      });
    }

    test('texto decomposto (NFD) dá o mesmo que composto', () {
      // "ã" escrito como "a" + til combinado (U+0303).
      expect(normalizeForSearch('mãe'), 'mae');
    });

    test('é idempotente', () {
      for (final input in cases.keys) {
        final once = normalizeForSearch(input);
        expect(normalizeForSearch(once), once);
      }
    });
  });
}
