import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/design_system/tokens/app_dimensions.dart';
import 'package:talking_hands/design_system/tokens/app_tokens.dart';

/// Chip de filtro (por exemplo, as categorias do Gestuário).
///
/// Selecionado: fundo `primary` **e** um visto. O estado nunca depende só da
/// cor (DeafSpace, princípio 4).
class AppChip extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    super.key,
  });

  final String label;
  final bool selected;

  /// `null` desativa o chip.
  final ValueChanged<bool>? onSelected;

  /// Ícone opcional quando não está selecionado (selecionado mostra o visto).
  final IconData? icon;

  static const _iconSize = 18.0;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final theme = Theme.of(context);
    final foreground = selected ? t.onPrimary : t.textPrimary;
    final leading = selected ? Icons.check_rounded : icon;

    return FilterChip(
      selected: selected,
      onSelected: onSelected,
      showCheckmark: false,
      avatar: leading == null
          ? null
          : Icon(leading, size: _iconSize, color: foreground),
      label: Text(label),
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: foreground,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
      color: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? t.primary : t.surface,
      ),
      side: BorderSide(color: selected ? t.primary : t.outline),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s,
        vertical: AppSpacing.xs,
      ),
      // O chip desenhado tem ~40 dp, mas a área de toque é alargada a 48.
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
    );
  }
}
