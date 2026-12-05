import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Verde da identidade original do Talking Hands.
const _seed = Color(0xFF4E8A3E);

abstract final class AppTheme {
  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  /// Raio dos cartões e listas agrupadas.
  static const cardRadius = 26.0;

  /// Fundo "agrupado" do iOS: cinzento claro no modo claro, preto no escuro.
  static Color backgroundColor(Brightness b) =>
      b == Brightness.light ? const Color(0xFFF2F2F7) : Colors.black;

  /// Cartões por cima do fundo agrupado.
  static Color groupedCardColor(Brightness b) =>
      b == Brightness.light ? Colors.white : const Color(0xFF1C1C1E);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: backgroundColor(brightness),
      // O iOS não tem o efeito de "onda" ao tocar.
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
        color: scheme.outlineVariant.withValues(alpha: 0.6),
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
