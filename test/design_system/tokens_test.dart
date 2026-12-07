import 'package:flutter_test/flutter_test.dart';
import 'package:talking_hands/design_system/tokens/app_dimensions.dart';
import 'package:talking_hands/design_system/tokens/app_tokens.dart';
import 'package:talking_hands/design_system/tokens/contrast.dart';

void main() {
  // A acessibilidade como teste automático: se um token de texto deixar de
  // ser legível sobre o seu fundo, a CI falha.
  for (final (mode, tokens) in [
    ('claro', AppTokens.lightTokens),
    ('escuro', AppTokens.darkTokens),
  ]) {
    group('contraste no modo $mode', () {
      for (final MapEntry(key: pair, value: (fg, bg))
          in tokens.textPairs.entries) {
        test('$pair cumpre 4.5:1', () {
          final ratio = contrastRatio(fg, bg);
          expect(
            ratio,
            greaterThanOrEqualTo(wcagAANormalText),
            reason: '$pair tem só ${ratio.toStringAsFixed(2)}:1',
          );
        });
      }
    });
  }

  group('dimensões', () {
    void expectAscending(List<double> values) {
      for (var i = 1; i < values.length; i++) {
        expect(values[i], greaterThan(values[i - 1]), reason: 'índice $i');
      }
    }

    test('a escala de espaçamento cresce e usa a grelha de 4', () {
      expectAscending(AppSpacing.scale);
      for (final v in AppSpacing.scale) {
        expect(v % 4, 0, reason: '$v não é múltiplo de 4');
      }
    });

    test('a escala de raios cresce', () {
      expectAscending(AppRadius.scale);
    });

    test('as durações estão entre 100 e 500 ms e crescem', () {
      final durations = [
        AppMotion.fast,
        AppMotion.normal,
        AppMotion.emphasized,
      ].map((d) => d.inMilliseconds.toDouble()).toList();
      expectAscending(durations);
      for (final ms in durations) {
        expect(ms, inInclusiveRange(100, 500));
      }
    });
  });
}
