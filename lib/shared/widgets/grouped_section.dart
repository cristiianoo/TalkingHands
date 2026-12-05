import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/app/theme.dart';

/// Lista agrupada com cantos arredondados, como nas Definições do iOS.
class GroupedSection extends StatelessWidget {
  const new({required this.children, super.key, this.header, this.footer});

  final String? header;
  final String? footer;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              child: Text(header!.toUpperCase(), style: muted),
            ),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
            child: Material(
              color: AppTheme.groupedCardColor(theme.brightness),
              child: Column(
                children: [
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0) const Divider(indent: 16),
                    children[i],
                  ],
                ],
              ),
            ),
          ),
          if (footer != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Text(footer!, style: muted),
            ),
        ],
      ),
    );
  }
}
