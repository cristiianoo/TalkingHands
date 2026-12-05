# Talking Hands

App Flutter para aprender Língua Gestual Portuguesa (LGP). Reescrita do projeto de PAP original (FlutterFlow). Roadmap e objetivos no [README.md](README.md).

## Comandos

O Flutter está em `~/development/flutter/bin` (pode não estar no `PATH` da shell do Claude).

```bash
flutter pub get
dart format .                      # a CI falha se houver ficheiros por formatar
flutter analyze                    # tem de dar "No issues found!"
flutter test
flutter run -d linux               # forma mais rápida de ver a app durante o desenvolvimento
dart run build_runner build -d     # regenerar *.g.dart (Drift, a partir da Fase 1)
```

Antes de dar uma tarefa por terminada: `dart format`, `flutter analyze` e `flutter test` têm de passar. É exatamente o que a CI (`.github/workflows/ci.yml`) verifica.

## Convenções (Flutter 3.50 / Dart 3.14, APIs recentes)

- **Material vem de um pacote à parte:** `import 'package:material_ui/material_ui.dart';`. Nunca `package:flutter/material.dart`. Widgets Cupertino vêm de `package:cupertino_ui/cupertino_ui.dart`, importados com `show`.
- **Constructors:** usar `const new({super.key});` em vez de repetir o nome da classe (regra `unnecessary_type_name_in_constructor`). O `dart fix --apply` converte automaticamente.
- **Lints:** `very_good_analysis`, com linhas até 80 colunas, dependências ordenadas no `pubspec.yaml` e `unawaited(...)` para Futures que não se esperam.
- **Estado:** Riverpod 3 (`Notifier`/`NotifierProvider`), sem geração de código.
- **Navegação:** go_router com `StatefulShellRoute.indexedStack` em [lib/app/router.dart](lib/app/router.dart). As rotas ficam em `Routes`, com caminhos em português (`/gestuario`).
- **Estrutura:** organizada por funcionalidade, em `lib/features/<feature>/`. O que é partilhado vai para `lib/shared/`, e o arranque da app para `lib/app/`.
- **Idioma:** textos da interface, comentários e nomes de testes em **português de Portugal**. Identificadores do código em inglês.

## Design (inspirado no iOS 26)

Usa sempre os componentes partilhados, e não os equivalentes do Material:

- [`LargeTitlePage`](lib/shared/widgets/large_title_page.dart): todas as páginas de topo (título grande que encolhe para uma barra de vidro).
- [`GroupedSection`](lib/shared/widgets/grouped_section.dart): listas agrupadas com cantos de 26 px (`AppTheme.cardRadius`).
- [`Glass`](lib/shared/widgets/glass.dart) / [`GlassNavBar`](lib/shared/widgets/glass_nav_bar.dart): superfícies translúcidas desfocadas.
- Cores de fundo e de cartões: usa `AppTheme.backgroundColor` e `AppTheme.groupedCardColor`, nunca cores fixas.
- Sem efeito de onda ao tocar (`NoSplash`) e com transições de página Cupertino.
- O conteúdo corre por trás da barra flutuante (`extendBody`), por isso as listas precisam de espaço no fim. `LargeTitlePage` já trata disso.

Para rever alterações visuais, usa a skill `/screens`.

## Acessibilidade

É uma app para a comunidade surda, por isso a acessibilidade é um requisito. Texto sobre vidro precisa de contraste mínimo de 4.5:1, todos os controlos precisam de etiquetas `Semantics` e os vídeos precisam de alternativas em texto. Pede a revisão ao agente `a11y-reviewer` depois de mudanças de interface.

## Conteúdo

Os vídeos e imagens dos gestos são conteúdo protegido e **nunca** entram no repositório. Usa conteúdo provisório.
