import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/design_system/tokens/app_dimensions.dart';
import 'package:talking_hands/design_system/tokens/app_tokens.dart';

/// Cartão mate sobre o fundo da página.
///
/// Com [onTap], torna-se um botão: ganha o véu ao premir, o anel de foco e
/// `Semantics(button: true)`. Sem [onTap], é só uma superfície.
class AppCard extends StatelessWidget {
  const new({
    required this.child,
    this.onTap,
    this.semanticLabel,
    this.padding = const EdgeInsets.all(AppSpacing.l),
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;

  /// Substitui o texto lido pelos leitores de ecrã (útil quando o cartão
  /// tem vários textos e uma só ação).
  final String? semanticLabel;

  final EdgeInsetsGeometry padding;

  static const _shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppRadius.l)),
  );

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final content = Padding(padding: padding, child: child);

    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: Material(
        color: t.surface,
        // Contorno fino: no modo claro o cartão e o fundo são ambos mate e
        // quase iguais (de propósito); o contorno dá-lhe a forma.
        shape: _shape.copyWith(side: BorderSide(color: t.outline, width: 0.5)),
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? content
            : InkWell(
                onTap: onTap,
                overlayColor: WidgetStateProperty.resolveWith(
                  (s) => s.contains(WidgetState.pressed)
                      ? t.textPrimary.withValues(alpha: 0.06)
                      : s.contains(WidgetState.focused) ||
                            s.contains(WidgetState.hovered)
                      ? t.textPrimary.withValues(alpha: 0.04)
                      : null,
                ),
                child: content,
              ),
      ),
    );
  }
}
