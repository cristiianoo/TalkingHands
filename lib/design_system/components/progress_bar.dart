import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/design_system/tokens/app_dimensions.dart';
import 'package:talking_hands/design_system/tokens/app_tokens.dart';

/// Barra de progresso (lição, categoria, objetivo do dia).
class ProgressBar extends StatelessWidget {
  const new({required this.value, required this.semanticLabel, super.key});

  /// Entre 0 e 1. Valores fora do intervalo são limitados.
  final double value;

  /// O que está a ser medido, por exemplo "Progresso da lição". O leitor de
  /// ecrã junta a percentagem.
  final String semanticLabel;

  static const _height = 8.0;
  static const _radius = BorderRadius.all(Radius.circular(AppRadius.pill));

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final clamped = value.clamp(0.0, 1.0);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      label: semanticLabel,
      value: '${(clamped * 100).round()}%',
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: _radius,
          child: SizedBox(
            height: _height,
            child: ColoredBox(
              color: t.outline,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                // Anima a partir do valor anterior: mostra o que mudou.
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: clamped),
                  duration: reduceMotion ? Duration.zero : AppMotion.normal,
                  curve: AppMotion.standard,
                  builder: (context, v, _) => FractionallySizedBox(
                    widthFactor: v,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: t.primary,
                        borderRadius: _radius,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
