import 'package:material_ui/material_ui.dart';

// Valores que não mudam entre claro e escuro: constantes simples, fora do
// ThemeExtension. Espaçamento e raio espelham as coleções do Figma com o
// mesmo nome.

/// Escala de espaçamento (grelha de 4).
abstract final class AppSpacing {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Por ordem crescente. Usado nos testes para validar a escala.
  static const List<double> scale = [xs, s, m, l, xl, xxl, xxxl];
}

/// Raios dos cantos.
abstract final class AppRadius {
  /// Elementos pequenos dentro de cartões (etiquetas, miniaturas).
  static const double s = 12;

  /// Botões, campos e opções de resposta.
  static const double m = 18;

  /// Cartões, listas agrupadas e o vídeo.
  static const double l = 26;

  /// Cápsula (barra flutuante, chips).
  static const double pill = 999;

  static const List<double> scale = [s, m, l, pill];
}

/// Durações e curvas das animações.
///
/// Regra: só se anima o que responde a uma ação de quem usa a app (tocar,
/// abrir, confirmar). Respeitar sempre `MediaQuery.disableAnimationsOf`.
abstract final class AppMotion {
  /// Trocas de estado pequenas (ícone selecionado, cor de um botão).
  static const Duration fast = Duration(milliseconds: 150);

  /// Entradas e saídas de elementos (mensagens, folhas).
  static const Duration normal = Duration(milliseconds: 250);

  /// Movimentos grandes que mostram para onde algo foi (o indicador da barra
  /// flutuante a deslizar).
  static const Duration emphasized = Duration(milliseconds: 420);

  static const Curve standard = Curves.easeOutCubic;

  /// Ligeiro "overshoot", como uma mola. Usar só com [emphasized].
  static const Curve spring = Curves.easeOutBack;
}

/// Superfícies de vidro (barra flutuante e cabeçalho que encolhe).
abstract final class AppGlass {
  /// Desfoque do que passa por trás (sigma).
  static const double blur = 24;

  /// Opacidade da superfície por cima do desfoque, na barra flutuante.
  static const double barTint = 0.55;

  /// No cabeçalho é mais opaca: o título tem de se ler sobre qualquer
  /// conteúdo.
  static const double headerTint = 0.75;
}
