import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/design_system/tokens/app_dimensions.dart';
import 'package:talking_hands/design_system/tokens/app_tokens.dart';

enum AnswerState {
  /// Ainda por responder: pode tocar-se.
  idle,

  /// A resposta certa (a escolhida, ou a que devia ter sido escolhida).
  correct,

  /// A opção escolhida, e errada.
  incorrect,

  /// Depois de responder, as outras opções ficam atenuadas e sem toque.
  faded,
}

/// Opção de resposta num exercício.
///
/// Serve os dois sentidos: vídeo → palavra (só [label]) e palavra → vídeo
/// ([media] com o vídeo e [label] como texto alternativo/legenda).
///
/// Certo e errado usam **cor, ícone e texto** ao mesmo tempo: quem não
/// distingue verde de vermelho percebe na mesma (DeafSpace, princípio 4).
class AnswerOption extends StatelessWidget {
  const new({
    required this.label,
    required this.onTap,
    this.state = AnswerState.idle,
    this.media,
    super.key,
  });

  final String label;

  /// Só é usado no estado [AnswerState.idle].
  final VoidCallback? onTap;

  final AnswerState state;

  /// Vídeo ou imagem acima do texto (exercício palavra → vídeo).
  final Widget? media;

  /// Opacidade da cor de certo/errado no fundo da opção. Baixa de propósito:
  /// o texto do veredicto, na mesma cor, tem de manter 4.5:1 (há um teste).
  static const tintOpacity = 0.06;

  static const _minHeight = 56.0;
  static const _iconSize = 22.0;
  static const _borderWidth = 1.5;
  static const _fadedOpacity = 0.5;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final (
      Color border,
      Color fill,
      IconData? icon,
      String? verdict,
    ) = switch (state) {
      AnswerState.idle ||
      AnswerState.faded => (t.outline, t.surface, null, null),
      AnswerState.correct => (
        t.success,
        t.success.withValues(alpha: tintOpacity),
        Icons.check_circle_rounded,
        'Certa',
      ),
      AnswerState.incorrect => (
        t.danger,
        t.danger.withValues(alpha: tintOpacity),
        Icons.cancel_rounded,
        'Errada',
      ),
    };
    final accent = switch (state) {
      AnswerState.correct => t.success,
      AnswerState.incorrect => t.danger,
      _ => t.textPrimary,
    };
    final enabled = state == AnswerState.idle && onTap != null;
    final shape = RoundedRectangleBorder(
      borderRadius: const BorderRadius.all(Radius.circular(AppRadius.m)),
      side: BorderSide(color: border, width: _borderWidth),
    );

    final text = Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: textTheme.titleMedium?.copyWith(
              color: t.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        if (icon != null && verdict != null) ...[
          const SizedBox(width: AppSpacing.s),
          Icon(icon, color: accent, size: _iconSize),
          const SizedBox(width: AppSpacing.xs),
          Text(
            verdict,
            style: textTheme.labelLarge?.copyWith(
              color: accent,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );

    return Semantics(
      button: enabled,
      enabled: state == AnswerState.idle ? onTap != null : null,
      label: verdict == null ? label : '$label, $verdict',
      excludeSemantics: true,
      child: AnimatedOpacity(
        opacity: state == AnswerState.faded ? _fadedOpacity : 1,
        duration: reduceMotion ? Duration.zero : AppMotion.fast,
        child: Material(
          color: fill,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? onTap : null,
            overlayColor: WidgetStatePropertyAll(
              t.textPrimary.withValues(alpha: 0.06),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _minHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.l,
                  vertical: AppSpacing.m,
                ),
                child: media == null
                    ? Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: text,
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        spacing: AppSpacing.s,
                        children: [media!, text],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
