import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/design_system/tokens/app_dimensions.dart';
import 'package:talking_hands/design_system/tokens/app_tokens.dart';

abstract final class AppTheme {
  static final ThemeData light = _build(
    AppTokens.lightTokens,
    Brightness.light,
  );
  static final ThemeData dark = _build(AppTokens.darkTokens, Brightness.dark);

  static ThemeData _build(AppTokens t, Brightness brightness) {
    // O ColorScheme do Material é derivado dos tokens (e não de uma cor
    // semente), para os widgets do Material ficarem coerentes com o resto.
    final scheme = ColorScheme(
      brightness: brightness,
      primary: t.primary,
      onPrimary: t.onPrimary,
      secondary: t.light,
      onSecondary: t.onLight,
      error: t.danger,
      onError: t.background,
      surface: t.surface,
      onSurface: t.textPrimary,
      onSurfaceVariant: t.textSecondary,
      surfaceContainer: t.surface,
      outline: t.outline,
      outlineVariant: t.outline,
    );

    final base = ThemeData(brightness: brightness, fontFamily: 'Lexend');

    return base.copyWith(
      colorScheme: scheme,
      // Tokens do design system: acessíveis com `context.tokens`.
      extensions: [t],
      scaffoldBackgroundColor: t.background,
      textTheme: base.textTheme.apply(
        bodyColor: t.textPrimary,
        displayColor: t.textPrimary,
      ),
      iconTheme: IconThemeData(color: t.textSecondary),
      listTileTheme: ListTileThemeData(
        iconColor: t.textSecondary,
        textColor: t.textPrimary,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
      ),
      // DeafSpace: sem "onda" brilhante ao tocar.
      splashFactory: NoSplash.splashFactory,
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          // Deslizar da esquerda para voltar, em todas as plataformas.
          for (final platform in TargetPlatform.values)
            platform: const CupertinoPageTransitionsBuilder(),
        },
      ),
      dividerTheme: DividerThemeData(
        space: 0.5,
        thickness: 0.5,
        color: t.outline,
      ),
    );
  }
}

/// Tema escolhido pelo utilizador. Por omissão segue o sistema.
/// (A persistência entre sessões chega na Fase 4.)
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  // Método explícito em vez de expor `state` à UI.
  // ignore: use_setters_to_change_properties
  void set(ThemeMode mode) => state = mode;
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
