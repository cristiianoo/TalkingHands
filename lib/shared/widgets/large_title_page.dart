import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

/// Página com título grande que encolhe ao fazer scroll, ao estilo iOS:
/// o título grande desaparece por baixo de uma barra de vidro, onde surge
/// uma versão pequena e centrada.
class LargeTitlePage extends StatelessWidget {
  const new({required this.title, required this.slivers, super.key});

  final String title;
  final List<Widget> slivers;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: _LargeTitleDelegate(
              title: title,
              topPadding: padding.top,
            ),
          ),
          ...slivers,
          // Espaço para o fim da lista não ficar atrás da barra flutuante.
          SliverToBoxAdapter(child: SizedBox(height: padding.bottom + 16)),
        ],
      ),
    );
  }
}

class _LargeTitleDelegate extends SliverPersistentHeaderDelegate {
  new({required this.title, required this.topPadding});

  final String title;
  final double topPadding;

  static const _toolbarHeight = 44.0;
  static const _largeTitleHeight = 56.0;

  @override
  double get minExtent => topPadding + _toolbarHeight;

  @override
  double get maxExtent => topPadding + _toolbarHeight + _largeTitleHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // 0 = título grande visível; 1 = barra totalmente encolhida.
    final t = (shrinkOffset / _largeTitleHeight).clamp(0.0, 1.0);

    return Stack(
      fit: StackFit.expand,
      children: [
        Opacity(
          opacity: t,
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor.withValues(alpha: 0.7),
                  border: Border(
                    bottom: BorderSide(
                      color: scheme.outlineVariant.withValues(alpha: 0.5),
                      width: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: topPadding,
          left: 56,
          right: 56,
          height: _toolbarHeight,
          child: ExcludeSemantics(
            child: Opacity(
              opacity: t,
              child: Center(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 6,
          child: Opacity(
            opacity: 1 - t,
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  bool shouldRebuild(_LargeTitleDelegate oldDelegate) =>
      oldDelegate.title != title || oldDelegate.topPadding != topPadding;
}
