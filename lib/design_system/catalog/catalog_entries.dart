import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/design_system/components/answer_option.dart';
import 'package:talking_hands/design_system/components/app_button.dart';
import 'package:talking_hands/design_system/components/app_card.dart';
import 'package:talking_hands/design_system/components/app_chip.dart';
import 'package:talking_hands/design_system/components/empty_state.dart';
import 'package:talking_hands/design_system/components/grouped_section.dart';
import 'package:talking_hands/design_system/components/progress_bar.dart';
import 'package:talking_hands/design_system/components/search_field.dart';
import 'package:talking_hands/design_system/components/streak_badge.dart';
import 'package:talking_hands/design_system/components/video_frame.dart';
import 'package:talking_hands/design_system/tokens/app_dimensions.dart';

/// Uma entrada do catálogo: um componente e os seus estados.
class CatalogEntry {
  const new({
    required this.name,
    required this.description,
    required this.examples,
  });

  final String name;
  final String description;

  /// Cada exemplo tem uma etiqueta (o estado) e o widget.
  final List<(String, WidgetBuilder)> examples;
}

/// Registo dos componentes. **Um componente novo só está terminado quando
/// tem aqui a sua entrada** (ver DESIGN_SYSTEM.md).
final List<CatalogEntry> catalogEntries = [
  CatalogEntry(
    name: 'AppButton',
    description: 'Ações. Só um primary (cor luz) por ecrã.',
    examples: [
      ('primary', (_) => AppButton(label: 'Começar lição', onPressed: () {})),
      (
        'primary · loading',
        (_) => AppButton(label: 'A guardar', loading: true, onPressed: () {}),
      ),
      (
        'primary · desativado',
        (_) => const AppButton(label: 'Começar lição', onPressed: null),
      ),
      (
        'secondary com ícone',
        (_) => AppButton(
          label: 'Ver mais tarde',
          icon: Icons.schedule_rounded,
          variant: AppButtonVariant.secondary,
          onPressed: () {},
        ),
      ),
      (
        'quiet',
        (_) => AppButton(
          label: 'Saltar',
          variant: AppButtonVariant.quiet,
          onPressed: () {},
        ),
      ),
      (
        'expand',
        (_) => AppButton(label: 'Continuar', expand: true, onPressed: () {}),
      ),
    ],
  ),
  CatalogEntry(
    name: 'AppCard',
    description: 'Superfície mate. Com onTap passa a ser um botão.',
    examples: [
      ('estático', (_) => const AppCard(child: Text('Palavra do dia'))),
      (
        'tocável',
        (_) => AppCard(
          onTap: () {},
          child: const ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Cores'),
            subtitle: Text('12 gestos'),
            trailing: Icon(Icons.chevron_right_rounded),
          ),
        ),
      ),
    ],
  ),
  CatalogEntry(
    name: 'AppChip',
    description: 'Filtros. Selecionado = cor + visto.',
    examples: [
      ('interativo', (_) => const _ChipDemo()),
      (
        'desativado',
        (_) =>
            const AppChip(label: 'Números', selected: false, onSelected: null),
      ),
    ],
  ),
  CatalogEntry(
    name: 'ProgressBar',
    description: 'Progresso de 0 a 1, anunciado em percentagem.',
    examples: [
      ('0%', (_) => const ProgressBar(value: 0, semanticLabel: 'Exemplo')),
      ('40%', (_) => const ProgressBar(value: 0.4, semanticLabel: 'Exemplo')),
      ('100%', (_) => const ProgressBar(value: 1, semanticLabel: 'Exemplo')),
    ],
  ),
  CatalogEntry(
    name: 'AnswerOption',
    description: 'Opção de exercício. Certo/errado com cor, ícone e texto.',
    examples: [
      for (final state in AnswerState.values)
        (
          state.name,
          (_) => AnswerOption(label: 'Amarelo', state: state, onTap: () {}),
        ),
      (
        'com vídeo (da palavra para o gesto)',
        (_) => AnswerOption(
          label: 'Opção A',
          onTap: () {},
          media: const VideoFrame(
            semanticLabel: 'Gesto provisório',
            aspectRatio: 16 / 9,
          ),
        ),
      ),
    ],
  ),
  CatalogEntry(
    name: 'EmptyState',
    description: 'Diz o estado e como sair dele.',
    examples: [
      (
        'com ação',
        (_) => EmptyState(
          icon: Icons.favorite_outline_rounded,
          title: 'Ainda não tens favoritos',
          message: 'Toca no coração de um gesto para o guardares aqui.',
          action: AppButton(
            label: 'Abrir o Gestuário',
            variant: AppButtonVariant.secondary,
            onPressed: () {},
          ),
        ),
      ),
    ],
  ),
  CatalogEntry(
    name: 'StreakBadge',
    description: 'Dias seguidos. Acende-se depois de praticar.',
    examples: [
      (
        'praticou hoje',
        (_) => const StreakBadge(days: 12, practicedToday: true),
      ),
      (
        'ainda não praticou',
        (_) => const StreakBadge(days: 12, practicedToday: false),
      ),
    ],
  ),
  CatalogEntry(
    name: 'SearchField',
    description: 'Pesquisa. Botão de limpar só com texto.',
    examples: [('vazio', (_) => SearchField(onChanged: (_) {}))],
  ),
  CatalogEntry(
    name: 'VideoFrame',
    description: 'Vídeo sobre a parede. Alternativa em texto obrigatória.',
    examples: [
      (
        'marcador + legenda',
        (_) => const Center(
          child: SizedBox(
            width: 220,
            child: VideoFrame(
              semanticLabel: 'Gesto de amarelo',
              caption: 'Amarelo',
            ),
          ),
        ),
      ),
    ],
  ),
  CatalogEntry(
    name: 'GroupedSection',
    description: 'Lista agrupada (Definições).',
    examples: [
      (
        'com título e rodapé',
        (_) => const GroupedSection(
          header: 'Aparência',
          footer: 'Segue o modo do sistema por omissão.',
          children: [
            ListTile(title: Text('Tema')),
            ListTile(title: Text('Tamanho do texto')),
          ],
        ),
      ),
    ],
  ),
];

class _ChipDemo extends StatefulWidget {
  const new();

  @override
  State<_ChipDemo> createState() => _ChipDemoState();
}

class _ChipDemoState extends State<_ChipDemo> {
  final _selected = {'Cores'};

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.s,
      children: [
        for (final label in ['Letras', 'Cores', 'Família'])
          AppChip(
            label: label,
            icon: Icons.label_outline_rounded,
            selected: _selected.contains(label),
            onSelected: (v) => setState(
              () => v ? _selected.add(label) : _selected.remove(label),
            ),
          ),
      ],
    );
  }
}
