import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/design_system/tokens/app_dimensions.dart';
import 'package:talking_hands/design_system/tokens/app_tokens.dart';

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
          SliverToBoxAdapter(
            child: SizedBox(height: padding.bottom + AppSpacing.l),
          ),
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

  /// Espaço de cada lado do título pequeno, para caber um botão de voltar.
  static const _sideInset = 56.0;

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
    final tokens = context.tokens;
    // 0 = título grande visível; 1 = barra totalmente encolhida.
    final progress = (shrinkOffset / _largeTitleHeight).clamp(0.0, 1.0);

    return Stack(
      fit: StackFit.expand,
      children: [
        Opacity(
          opacity: progress,
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: AppGlass.blur,
                sigmaY: AppGlass.blur,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: tokens.background.withValues(
                    alpha: AppGlass.headerTint,
                  ),
                  border: Border(
                    bottom: BorderSide(color: tokens.outline, width: 0.5),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: topPadding,
          left: _sideInset,
          right: _sideInset,
          height: _toolbarHeight,
          child: ExcludeSemantics(
            child: Opacity(
              opacity: progress,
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
          left: AppSpacing.l,
          right: AppSpacing.l,
          bottom: AppSpacing.s,
          child: Opacity(
            opacity: 1 - progress,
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
