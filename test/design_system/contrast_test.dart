import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/design_system/tokens/contrast.dart';

void main() {
  group('contrastRatio', () {
    const black = Color(0xFF000000);
    const white = Color(0xFFFFFFFF);

    test('preto com branco dá 21:1 (o máximo)', () {
      expect(contrastRatio(black, white), closeTo(21, 0.01));
    });

    test('uma cor consigo própria dá 1:1 (o mínimo)', () {
      const teal = Color(0xFF4F7C78);
      expect(contrastRatio(teal, teal), closeTo(1, 0.001));
    });

    test('a ordem dos argumentos não importa', () {
      const a = Color(0xFF1F2E2C);
      const b = Color(0xFFEEF0EC);
      expect(contrastRatio(a, b), closeTo(contrastRatio(b, a), 0.0001));
    });

    // Valores de referência conhecidos (WebAIM Contrast Checker).
    test('#767676 sobre branco dá ~4.54:1 (o cinzento mais claro AA)', () {
      expect(
        contrastRatio(const Color(0xFF767676), white),
        closeTo(4.54, 0.01),
      );
    });

    test('#777777 sobre branco já falha o AA (~4.48:1)', () {
      final ratio = contrastRatio(const Color(0xFF777777), white);
      expect(ratio, closeTo(4.48, 0.01));
      expect(ratio, lessThan(wcagAANormalText));
    });

    test('branco sobre a parede DeafSpace (#4F7C78) dá ~4.68:1', () {
      expect(
        contrastRatio(white, const Color(0xFF4F7C78)),
        closeTo(4.68, 0.01),
      );
    });
  });
}
