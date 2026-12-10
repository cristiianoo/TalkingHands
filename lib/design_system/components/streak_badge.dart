import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/design_system/tokens/app_dimensions.dart';
import 'package:talking_hands/design_system/tokens/app_tokens.dart';

/// Sequência de dias seguidos a praticar.
///
/// - Já praticou hoje: acende-se na cor *luz* (a recompensa visível).
/// - Ainda não praticou hoje: contorno apagado e a palavra "hoje?", para
///   lembrar sem ser só pela cor.
class StreakBadge extends StatelessWidget {
  const new({required this.days, required this.practicedToday, super.key});

  final int days;
  final bool practicedToday;

  static const _iconSize = 20.0;

  /// Texto lido pelos leitores de ecrã. Público para ser reutilizado (por
  /// exemplo, na lista de amigos).
  static String describe(int days, {required bool practicedToday}) {
    final count = days == 1 ? '1 dia seguido' : '$days dias seguidos';
    return practicedToday
        ? 'Sequência de $count'
        : 'Sequência de $count, ainda não praticaste hoje';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final foreground = practicedToday ? t.onLight : t.textSecondary;

    return Semantics(
      label: describe(days, practicedToday: practicedToday),
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: practicedToday ? t.light : t.surface,
          shape: StadiumBorder(
            side: practicedToday
                ? BorderSide.none
                : BorderSide(color: t.outline),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.m,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                practicedToday
                    ? Icons.local_fire_department_rounded
                    : Icons.local_fire_department_outlined,
                size: _iconSize,
                color: foreground,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                practicedToday ? '$days' : '$days · hoje?',
                style: textTheme.labelLarge?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
