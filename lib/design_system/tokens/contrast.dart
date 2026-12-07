import 'package:material_ui/material_ui.dart';

/// Contraste mínimo da WCAG 2.2 (nível AA) para texto normal.
const double wcagAANormalText = 4.5;

/// Razão de contraste entre duas cores, segundo a WCAG 2.2.
///
/// Devolve um valor entre 1 (cores iguais) e 21 (preto com branco).
/// A ordem dos argumentos não importa. Ignora a opacidade (alpha): assume
/// cores opacas.
///
/// Definições oficiais:
///  * razão de contraste: https://www.w3.org/TR/WCAG22/#dfn-contrast-ratio
///  * luminância relativa: https://www.w3.org/TR/WCAG22/#dfn-relative-luminance
double contrastRatio(Color a, Color b) {
  // `computeLuminance()` já implementa a luminância relativa da WCAG
  // (linearização sRGB + pesos 0.2126/0.7152/0.0722) e é testada pelo
  // próprio Flutter. Só falta a razão: (mais clara + 0.05) / (mais escura +
  // 0.05). O 0.05 representa o brilho do ecrã refletido, e evita a divisão
  // por zero no preto.
  final la = a.withValues(alpha: 1).computeLuminance();
  final lb = b.withValues(alpha: 1).computeLuminance();
  final (lighter, darker) = la >= lb ? (la, lb) : (lb, la);
  return (lighter + 0.05) / (darker + 0.05);
}
