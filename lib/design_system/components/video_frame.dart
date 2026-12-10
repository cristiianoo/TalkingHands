import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/design_system/tokens/app_dimensions.dart';
import 'package:talking_hands/design_system/tokens/app_tokens.dart';

/// Moldura do vídeo de um gesto, sobre a *parede* (DeafSpace, princípio 1).
///
/// Na Fase 2 o [child] passa a ser o leitor de vídeo. Sem [child] (vídeo
/// ainda não descarregado, ou conteúdo provisório) mostra um marcador.
///
/// [semanticLabel] é obrigatório: é a alternativa em texto ao vídeo
/// (por exemplo, "Gesto de amarelo"), lida pelos leitores de ecrã.
class VideoFrame extends StatelessWidget {
  const new({
    required this.semanticLabel,
    this.child,
    this.aspectRatio = defaultAspectRatio,
    this.caption,
    super.key,
  });

  /// 4:5, vertical: quem gesticula precisa do espaço da cabeça à cintura,
  /// com os braços abertos.
  static const double defaultAspectRatio = 4 / 5;

  final String semanticLabel;
  final Widget? child;
  final double aspectRatio;

  /// Legenda opcional por cima da parede, em baixo (por exemplo, a palavra).
  final String? caption;

  static const _placeholderIconSize = 56.0;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      image: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(AppRadius.l)),
          child: ColoredBox(
            color: t.wall,
            child: Stack(
              fit: StackFit.expand,
              children: [
                child ??
                    Center(
                      child: Icon(
                        Icons.sign_language_rounded,
                        size: _placeholderIconSize,
                        color: t.onWall.withValues(alpha: 0.6),
                      ),
                    ),
                if (caption != null)
                  Positioned(
                    left: AppSpacing.l,
                    right: AppSpacing.l,
                    bottom: AppSpacing.l,
                    child: Text(
                      caption!,
                      textAlign: TextAlign.center,
                      style: textTheme.titleLarge?.copyWith(
                        color: t.onWall,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
