import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/design_system/tokens/app_dimensions.dart';
import 'package:talking_hands/design_system/tokens/app_tokens.dart';

/// Lista agrupada com cantos arredondados, como nas Definições do iOS.
class GroupedSection extends StatelessWidget {
  const new({required this.children, super.key, this.header, this.footer});

  final String? header;
  final String? footer;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = context.tokens;
    final muted = theme.textTheme.bodySmall?.copyWith(color: t.textSecondary);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        AppSpacing.s,
        AppSpacing.l,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.l,
                0,
                AppSpacing.l,
                AppSpacing.s,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  header!,
                  style: muted?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.l),
            child: Material(
              color: t.surface,
              child: Column(
                children: [
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0) const Divider(indent: AppSpacing.l),
                    children[i],
                  ],
                ],
              ),
            ),
          ),
          if (footer != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.l,
                AppSpacing.s,
                AppSpacing.l,
                0,
              ),
              child: Text(footer!, style: muted),
            ),
        ],
      ),
    );
  }
}
