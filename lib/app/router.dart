import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/design_system/catalog/catalog_page.dart';
import 'package:talking_hands/design_system/components/glass_nav_bar.dart';
import 'package:talking_hands/features/dictionary/dictionary_page.dart';
import 'package:talking_hands/features/home/home_page.dart';
import 'package:talking_hands/features/settings/settings_page.dart';

abstract final class Routes {
  static const home = '/';
  static const dictionary = '/gestuario';
  static const settings = '/definicoes';

  /// Catálogo do design system. Só existe em debug.
  static const catalog = '/dev/catalogo';
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: Routes.home,
    routes: [
      // Cada separador tem a sua própria pilha de navegação (indexedStack):
      // um gesto aberto no Gestuário não se perde ao mudar de separador.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.dictionary,
                builder: (context, state) => const DictionaryPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.settings,
                builder: (context, state) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
      // Fora da shell: ecrã inteiro, sem a barra de separadores. Em release
      // a rota nem existe (kDebugMode é uma constante: o código é removido).
      if (kDebugMode)
        GoRoute(
          path: Routes.catalog,
          builder: (context, state) => const CatalogPage(),
        ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class _AppShell extends StatelessWidget {
  const new({required this.shell});

  final StatefulNavigationShell shell;

  static const _items = [
    GlassNavItem(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      label: 'Início',
    ),
    GlassNavItem(
      icon: Icons.search_rounded,
      selectedIcon: Icons.manage_search_rounded,
      label: 'Gestuário',
    ),
    GlassNavItem(
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings_rounded,
      label: 'Definições',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // O conteúdo corre por trás da barra flutuante (é isso que se vê
      // desfocado através do vidro).
      extendBody: true,
      body: shell,
      bottomNavigationBar: GlassNavBar(
        items: _items,
        currentIndex: shell.currentIndex,
        onTap: (index) => shell.goBranch(
          index,
          // Tocar no separador já ativo volta ao início dessa pilha.
          initialLocation: index == shell.currentIndex,
        ),
      ),
    );
  }
}
