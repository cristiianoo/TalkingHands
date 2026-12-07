import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/design_system/components/grouped_section.dart';
import 'package:talking_hands/design_system/components/large_title_page.dart';

/// Provisório: lista do alfabeto só para dar conteúdo ao scroll.
/// Na Fase 2 passa a ler os gestos da base de dados.
class DictionaryPage extends StatelessWidget {
  const new({super.key});

  static final List<String> _letters = [
    for (var c = 'A'.codeUnitAt(0); c <= 'Z'.codeUnitAt(0); c++)
      String.fromCharCode(c),
  ];

  @override
  Widget build(BuildContext context) {
    return LargeTitlePage(
      title: 'Gestuário',
      slivers: [
        SliverToBoxAdapter(
          child: GroupedSection(
            header: 'Letras',
            footer: 'Conteúdo provisório — os gestos chegam na Fase 2.',
            children: [
              for (final letter in _letters)
                ListTile(
                  title: Text(letter),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
