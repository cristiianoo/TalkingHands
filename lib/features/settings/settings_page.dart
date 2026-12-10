import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoSlidingSegmentedControl;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/app/router.dart';
import 'package:talking_hands/app/theme.dart';
import 'package:talking_hands/design_system/components/grouped_section.dart';
import 'package:talking_hands/design_system/components/large_title_page.dart';
import 'package:talking_hands/design_system/tokens/app_dimensions.dart';

class SettingsPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);

    return LargeTitlePage(
      title: 'Definições',
      slivers: [
        SliverToBoxAdapter(
          child: GroupedSection(
            header: 'Aparência',
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.m),
                child: SizedBox(
                  width: double.infinity,
                  child: CupertinoSlidingSegmentedControl<ThemeMode>(
                    groupValue: mode,
                    onValueChanged: (value) {
                      if (value != null) {
                        ref.read(themeModeProvider.notifier).set(value);
                      }
                    },
                    children: const {
                      ThemeMode.light: Text('Claro'),
                      ThemeMode.system: Text('Automático'),
                      ThemeMode.dark: Text('Escuro'),
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        const SliverToBoxAdapter(
          child: GroupedSection(
            header: 'Sobre',
            children: [
              ListTile(
                leading: Icon(Icons.info_outline_rounded),
                title: Text('Sobre a LGP'),
                trailing: Icon(Icons.chevron_right_rounded),
              ),
              ListTile(
                leading: Icon(Icons.favorite_outline_rounded),
                title: Text('Créditos'),
                trailing: Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
        ),
        if (kDebugMode)
          SliverToBoxAdapter(
            child: GroupedSection(
              header: 'Desenvolvimento',
              footer: 'Só aparece em modo debug.',
              children: [
                ListTile(
                  leading: const Icon(Icons.widgets_outlined),
                  title: const Text('Catálogo de componentes'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(Routes.catalog),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
