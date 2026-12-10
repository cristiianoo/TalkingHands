import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/design_system/tokens/app_palette.dart';

/// Cores do design system "DeafSpace" que mudam entre claro e escuro.
///
/// Espelham a coleção **Cor** do Figma ("Talking Hands — Design System").
/// Cada variável do Figma tem na descrição o campo Dart correspondente
/// (por exemplo, `Cor/texto/principal` → `textPrimary`).
///
/// Uso nos widgets: `context.tokens.textPrimary`.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const new({
    required this.background,
    required this.surface,
    required this.wall,
    required this.onWall,
    required this.textPrimary,
    required this.textSecondary,
    required this.primary,
    required this.onPrimary,
    required this.light,
    required this.onLight,
    required this.success,
    required this.danger,
    required this.outline,
  });

  /// Fundo das páginas.
  final Color background;

  /// Cartões, listas e vidro.
  final Color surface;

  /// Fundo atrás de quem gesticula nos vídeos (DeafSpace).
  final Color wall;
  final Color onWall;

  final Color textPrimary;
  final Color textSecondary;

  /// Elementos interativos e seleção.
  final Color primary;
  final Color onPrimary;

  /// A ação principal do ecrã (uma por ecrã).
  final Color light;
  final Color onLight;

  /// Resposta certa/errada: nunca usar só a cor, junta sempre ícone ou texto.
  final Color success;
  final Color danger;

  final Color outline;

  /// Modo claro (coleção Cor do Figma, modo Claro).
  static const lightTokens = AppTokens(
    background: AppPalette.mate100,
    surface: AppPalette.mate50,
    wall: AppPalette.parede500,
    onWall: AppPalette.branco,
    textPrimary: AppPalette.tinta900,
    textSecondary: AppPalette.tinta500,
    primary: AppPalette.parede600,
    onPrimary: AppPalette.branco,
    light: AppPalette.luz400,
    onLight: AppPalette.tinta900,
    success: AppPalette.verde600,
    danger: AppPalette.vermelho700,
    outline: AppPalette.mate300,
  );

  /// Modo escuro (coleção Cor do Figma, modo Escuro). Fundos "noite" mate em
  /// vez de preto puro: menos encandeamento, como pede o DeafSpace.
  static const darkTokens = AppTokens(
    background: AppPalette.noite900,
    surface: AppPalette.noite800,
    wall: AppPalette.parede600,
    onWall: AppPalette.branco,
    textPrimary: AppPalette.nevoa100,
    textSecondary: AppPalette.nevoa300,
    primary: AppPalette.parede300,
    onPrimary: AppPalette.noite900,
    light: AppPalette.luz400,
    onLight: AppPalette.tinta900,
    success: AppPalette.verde300,
    danger: AppPalette.vermelho200,
    outline: AppPalette.noite700,
  );

  /// Pares texto/fundo que têm de cumprir o contraste mínimo (4.5:1).
  /// O teste em `test/design_system/tokens_test.dart` percorre esta lista.
  /// Se criares um token de texto novo, acrescenta aqui o par.
  Map<String, (Color, Color)> get textPairs => {
    'textPrimary / background': (textPrimary, background),
    'textPrimary / surface': (textPrimary, surface),
    'textSecondary / background': (textSecondary, background),
    'textSecondary / surface': (textSecondary, surface),
    'onWall / wall': (onWall, wall),
    'onPrimary / primary': (onPrimary, primary),
    'onLight / light': (onLight, light),
    'success / surface': (success, surface),
    'danger / surface': (danger, surface),
    'primary / surface': (primary, surface),
    'primary / background': (primary, background),
  };

  @override
  AppTokens copyWith({
    Color? background,
    Color? surface,
    Color? wall,
    Color? onWall,
    Color? textPrimary,
    Color? textSecondary,
    Color? primary,
    Color? onPrimary,
    Color? light,
    Color? onLight,
    Color? success,
    Color? danger,
    Color? outline,
  }) {
    return AppTokens(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      wall: wall ?? this.wall,
      onWall: onWall ?? this.onWall,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      light: light ?? this.light,
      onLight: onLight ?? this.onLight,
      success: success ?? this.success,
      danger: danger ?? this.danger,
      outline: outline ?? this.outline,
    );
  }

  /// Interpolação usada pelo Flutter para animar a troca claro ↔ escuro.
  @override
  AppTokens lerp(AppTokens? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppTokens(
      background: l(background, other.background),
      surface: l(surface, other.surface),
      wall: l(wall, other.wall),
      onWall: l(onWall, other.onWall),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      primary: l(primary, other.primary),
      onPrimary: l(onPrimary, other.onPrimary),
      light: l(light, other.light),
      onLight: l(onLight, other.onLight),
      success: l(success, other.success),
      danger: l(danger, other.danger),
      outline: l(outline, other.outline),
    );
  }
}

extension AppTokensContext on BuildContext {
  /// Tokens de cor do tema atual.
  AppTokens get tokens => Theme.of(this).extension<AppTokens>()!;
}
