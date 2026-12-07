import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/design_system/tokens/app_dimensions.dart';
import 'package:talking_hands/design_system/tokens/app_tokens.dart';

/// Superfície translúcida com desfoque do que está por trás ("vidro fosco").
///
/// O desfoque só se nota quando há conteúdo a passar por baixo, por isso as
/// páginas usam `extendBody` para o conteúdo correr por trás da barra.
class Glass extends StatelessWidget {
  const new({
    required this.child,
    super.key,
    this.borderRadius = BorderRadius.zero,
    this.blur = AppGlass.blur,
    this.tintOpacity = AppGlass.barTint,
    this.border,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final double blur;

  /// Quanto da cor de superfície é misturado por cima do desfoque.
  /// Mais baixo = mais transparente.
  final double tintOpacity;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: t.surface.withValues(alpha: tintOpacity),
            borderRadius: borderRadius,
            border: border,
          ),
          child: child,
        ),
      ),
    );
  }
}
