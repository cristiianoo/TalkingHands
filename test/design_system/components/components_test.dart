import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/design_system/components/answer_option.dart';
import 'package:talking_hands/design_system/components/app_button.dart';
import 'package:talking_hands/design_system/components/app_card.dart';
import 'package:talking_hands/design_system/components/app_chip.dart';
import 'package:talking_hands/design_system/components/empty_state.dart';
import 'package:talking_hands/design_system/components/progress_bar.dart';
import 'package:talking_hands/design_system/components/search_field.dart';
import 'package:talking_hands/design_system/components/streak_badge.dart';
import 'package:talking_hands/design_system/components/video_frame.dart';
import 'package:talking_hands/design_system/tokens/app_tokens.dart';
import 'package:talking_hands/design_system/tokens/contrast.dart';

import '../../helpers/themed.dart';

void main() {
  group('AppCard', () {
    testWidgets('com onTap é um botão e reage ao toque', (tester) async {
      final semantics = tester.ensureSemantics();
      var taps = 0;
      await pumpThemed(
        tester,
        AppCard(onTap: () => taps++, child: const Text('Cores')),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('Cores')),
        isSemantics(isButton: true),
      );
      await tester.tap(find.text('Cores'));
      expect(taps, 1);
      semantics.dispose();
    });

    testWidgets('sem onTap não é anunciado como botão', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpThemed(tester, const AppCard(child: Text('Cores')));

      expect(
        tester.getSemantics(find.bySemanticsLabel('Cores')),
        isSemantics(isButton: false),
      );
      semantics.dispose();
    });
  });

  group('AppChip', () {
    testWidgets('selecionado mostra um visto e anuncia-o', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpThemed(
        tester,
        AppChip(label: 'Cores', selected: true, onSelected: (_) {}),
      );

      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Cores')),
        isSemantics(isSelected: true),
      );
      semantics.dispose();
    });

    testWidgets('tocar inverte a seleção', (tester) async {
      bool? value;
      await pumpThemed(
        tester,
        AppChip(label: 'Cores', selected: false, onSelected: (v) => value = v),
      );

      expect(find.byIcon(Icons.check_rounded), findsNothing);
      await tester.tap(find.text('Cores'));
      expect(value, isTrue);
    });

    testWidgets('alvo de toque de pelo menos 48 dp', (tester) async {
      await pumpThemed(
        tester,
        AppChip(label: 'A', selected: false, onSelected: (_) {}),
      );
      final size = tester.getSize(find.byType(AppChip));
      expect(size.height, greaterThanOrEqualTo(48));
    });
  });

  group('ProgressBar', () {
    testWidgets('anuncia a percentagem e limita a 0–100%', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpThemed(
        tester,
        const SizedBox(
          width: 200,
          child: ProgressBar(value: 0.6, semanticLabel: 'Lição'),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Lição')),
        isSemantics(value: '60%'),
      );

      await pumpThemed(
        tester,
        const SizedBox(
          width: 200,
          child: ProgressBar(value: 1.7, semanticLabel: 'Lição'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Lição')),
        isSemantics(value: '100%'),
      );
      semantics.dispose();
    });
  });

  group('AnswerOption', () {
    testWidgets('por responder: reage ao toque', (tester) async {
      var taps = 0;
      await pumpThemed(
        tester,
        AnswerOption(label: 'Amarelo', onTap: () => taps++),
      );
      await tester.tap(find.text('Amarelo'));
      expect(taps, 1);
    });

    testWidgets('certa e errada dizem-no por texto e ícone, não só cor', (
      tester,
    ) async {
      await pumpThemed(
        tester,
        Column(
          children: [
            AnswerOption(
              label: 'Amarelo',
              state: AnswerState.correct,
              onTap: () {},
            ),
            AnswerOption(
              label: 'Azul',
              state: AnswerState.incorrect,
              onTap: () {},
            ),
          ],
        ),
      );

      expect(find.text('Certa'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(find.text('Errada'), findsOneWidget);
      expect(find.byIcon(Icons.cancel_rounded), findsOneWidget);
    });

    testWidgets('o leitor de ecrã ouve o veredicto', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpThemed(
        tester,
        AnswerOption(
          label: 'Amarelo',
          state: AnswerState.correct,
          onTap: () {},
        ),
      );
      expect(find.bySemanticsLabel('Amarelo, Certa'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('depois de responder, as opções não reagem', (tester) async {
      var taps = 0;
      await pumpThemed(
        tester,
        AnswerOption(
          label: 'Verde',
          state: AnswerState.faded,
          onTap: () => taps++,
        ),
      );
      await tester.tap(find.text('Verde'), warnIfMissed: false);
      expect(taps, 0);
    });

    for (final (name, t) in [
      ('claro', AppTokens.lightTokens),
      ('escuro', AppTokens.darkTokens),
    ]) {
      test('o veredicto tem contraste AA sobre o fundo tingido ($name)', () {
        for (final accent in [t.success, t.danger]) {
          final fill = Color.alphaBlend(
            accent.withValues(alpha: AnswerOption.tintOpacity),
            t.surface,
          );
          expect(
            contrastRatio(accent, fill),
            greaterThanOrEqualTo(wcagAANormalText),
          );
          expect(
            contrastRatio(t.textPrimary, fill),
            greaterThanOrEqualTo(wcagAANormalText),
          );
        }
      });
    }
  });

  group('EmptyState', () {
    testWidgets('o título é um cabeçalho e a ação aparece', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpThemed(
        tester,
        EmptyState(
          icon: Icons.favorite_outline_rounded,
          title: 'Ainda não tens favoritos',
          message: 'Toca no coração de um gesto para o guardares aqui.',
          action: AppButton(
            label: 'Abrir o Gestuário',
            variant: AppButtonVariant.secondary,
            onPressed: () {},
          ),
        ),
      );

      expect(
        tester.getSemantics(find.text('Ainda não tens favoritos')),
        isSemantics(isHeader: true),
      );
      expect(find.text('Abrir o Gestuário'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('StreakBadge', () {
    test('descrição no singular e no plural', () {
      expect(
        StreakBadge.describe(1, practicedToday: true),
        'Sequência de 1 dia seguido',
      );
      expect(
        StreakBadge.describe(12, practicedToday: false),
        'Sequência de 12 dias seguidos, ainda não praticaste hoje',
      );
    });

    testWidgets('sem prática hoje, avisa por texto', (tester) async {
      await pumpThemed(
        tester,
        const StreakBadge(days: 3, practicedToday: false),
      );
      expect(find.textContaining('hoje?'), findsOneWidget);
    });
  });

  group('SearchField', () {
    testWidgets('limpar só aparece com texto e avisa com ""', (tester) async {
      final values = <String>[];
      await pumpThemed(
        tester,
        SizedBox(width: 320, child: SearchField(onChanged: values.add)),
      );

      expect(find.byTooltip('Limpar pesquisa'), findsNothing);
      await tester.enterText(find.byType(TextField), 'mãe');
      await tester.pump();
      expect(find.byTooltip('Limpar pesquisa'), findsOneWidget);

      await tester.tap(find.byTooltip('Limpar pesquisa'));
      await tester.pump();
      expect(values, ['mãe', '']);
      expect(find.text('mãe'), findsNothing);
      expect(find.byTooltip('Limpar pesquisa'), findsNothing);
    });
  });

  group('VideoFrame', () {
    testWidgets('tem alternativa em texto e proporção 4:5', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpThemed(
        tester,
        const SizedBox(
          width: 200,
          child: VideoFrame(semanticLabel: 'Gesto de amarelo'),
        ),
      );

      expect(find.bySemanticsLabel('Gesto de amarelo'), findsOneWidget);
      expect(tester.getSize(find.byType(VideoFrame)), const Size(200, 250));
      semantics.dispose();
    });
  });

  for (final MapEntry(key: name, value: theme) in themes.entries) {
    testWidgets('todos os componentes aguentam texto a 200% ($name)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpThemed(
        tester,
        theme: theme,
        textScale: 2,
        scroll: true,
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              const AppCard(child: Text('Palavra do dia: amarelo')),
              Wrap(
                children: [
                  AppChip(label: 'Cores', selected: true, onSelected: (_) {}),
                  AppChip(
                    label: 'Família',
                    selected: false,
                    onSelected: (_) {},
                  ),
                ],
              ),
              const ProgressBar(value: 0.4, semanticLabel: 'Lição'),
              AnswerOption(
                label: 'Amarelo',
                state: AnswerState.correct,
                onTap: () {},
              ),
              AnswerOption(
                label: 'Azul-celeste',
                state: AnswerState.incorrect,
                onTap: () {},
              ),
              const EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Nenhum gesto encontrado',
                message: 'Experimenta escrever só o início da palavra.',
              ),
              const Align(
                alignment: Alignment.centerLeft,
                child: StreakBadge(days: 128, practicedToday: false),
              ),
              SearchField(onChanged: (_) {}),
              const VideoFrame(
                semanticLabel: 'Gesto de amarelo',
                caption: 'Amarelo',
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
