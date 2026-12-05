import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

/// Superfície translúcida com desfoque do que está por trás ("vidro fosco").
///
/// O desfoque só se nota quando há conteúdo a passar por baixo, por isso as
/// páginas usam `extendBody` para o conteúdo correr por trás da barra.
class Glass extends StatelessWidget {
  const new({
    required this.child,
    super.key,
    this.borderRadius = BorderRadius.zero,
    this.blur = 24,
    this.tintOpacity = 0.6,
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
    final scheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surfaceContainer.withValues(alpha: tintOpacity),
            borderRadius: borderRadius,
            border: border,
          ),
          child: child,
        ),
      ),
    );
  }
}
