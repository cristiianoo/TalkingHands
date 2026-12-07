import 'package:material_ui/material_ui.dart';

/// Cores primitivas do design system "DeafSpace".
///
/// Espelham a coleção **Primitivas** do Figma. Não se usam diretamente nos
/// widgets: os widgets usam os papéis semânticos de `AppTokens`
/// (`context.tokens`), que apontam para estas cores.
abstract final class AppPalette {
  // Parede: o verde-azulado recomendado pelas diretrizes DeafSpace para o
  // fundo atrás de quem gesticula (contrasta com qualquer tom de pele).
  static const parede100 = Color(0xFFDCE8E6);
  static const parede300 = Color(0xFF8FB3AE);
  static const parede500 = Color(0xFF4F7C78);
  static const parede600 = Color(0xFF3B5F5C);

  // Mate: superfícies claras sem brilho (DeafSpace evita o encandeamento).
  static const mate50 = Color(0xFFF7F8F5);
  static const mate100 = Color(0xFFEEF0EC);
  static const mate300 = Color(0xFFC9CFC7);

  // Tinta: texto no modo claro.
  static const tinta500 = Color(0xFF4A5C59);
  static const tinta900 = Color(0xFF1F2E2C);

  // Noite: fundos do modo escuro.
  static const noite700 = Color(0xFF33423F);
  static const noite800 = Color(0xFF1A2422);
  static const noite900 = Color(0xFF121A19);

  // Névoa: texto no modo escuro.
  static const nevoa100 = Color(0xFFE6ECEA);
  static const nevoa300 = Color(0xFFA9B8B5);

  // Luz: a ação principal, como as campainhas luminosas da comunidade surda.
  static const luz400 = Color(0xFFF0B86E);

  // Feedback.
  static const verde300 = Color(0xFF7FD1A0);
  static const verde600 = Color(0xFF2B7A4B);
  static const vermelho200 = Color(0xFFF2B8B5);
  static const vermelho700 = Color(0xFFB3261E);

  static const branco = Color(0xFFFFFFFF);
}
