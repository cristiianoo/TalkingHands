# Talking Hands

App Flutter para aprender Língua Gestual Portuguesa (LGP). Reescrita do projeto de PAP original (FlutterFlow). Roadmap e objetivos no [README.md](README.md).

## Divisão do trabalho (importante)

O Cristiano quer escrever **cerca de metade do código**. O [README.md](README.md) marca cada tarefa com 🧑 (escreve ele), 🤖 (escreve o Claude) ou 🤝 (juntos).

- **Nunca implementar tarefas 🧑**, nem "só para adiantar". Para elas, o Claude:
  1. cria o ficheiro com a assinatura, a documentação e um `// TODO(tu):` que explica o objetivo e as alternativas;
  2. sempre que possível, escreve os testes primeiro (a falhar) para servirem de objetivo;
  3. depois de o Cristiano escrever, revê: o que está bem, o que melhorar e porquê. Sugere em vez de reescrever.
- Se uma tarefa não tem marca, pergunta de quem é antes de a escrever.
- Responder a dúvidas sobre uma tarefa 🧑 é ensinar (explicar o conceito, apontar a documentação, dar um exemplo noutro contexto), não entregar a solução.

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
- **Estrutura:** organizada por funcionalidade, em `lib/features/<feature>/`. Os dados ficam em `lib/data/`, o design system em `lib/design_system/` e o arranque da app em `lib/app/`.
- **Idioma:** textos da interface, comentários e nomes de testes em **português de Portugal**. Identificadores do código em inglês.

## Dados (Drift)

- Esquema em [tables.dart](lib/data/database/tables.dart) e consultas em [app_database.dart](lib/data/database/app_database.dart). O `*.g.dart` gerado entra no repositório; a CI confirma que está em dia.
- **Mudar o esquema:** subir `schemaVersion`, escrever o passo de migração e correr `dart run drift_dev make-migrations`. Isso guarda o esquema em `drift_schemas/` e gera os testes de migração em `test/drift/`.
- O conteúdo vem de `assets/content/content.json` (provisório, só palavras). É validado por `ContentBundle.parse` e copiado para a base de dados por `ContentImporter`, só quando a `version` sobe.
- Pesquisa sempre através de `normalizeForSearch` (a coluna `search_key`).
- Nos testes, usar `AppDatabase(NativeDatabase.memory())` e `databaseProvider.overrideWithValue(...)`.

## Design system (DeafSpace)

Lê o [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) antes de mexer em interface. Em resumo:

- **Nunca** escrever cores, espaçamentos, raios ou durações fixos nos widgets. Usar:
  - `context.tokens.<papel>` para cores ([app_tokens.dart](lib/design_system/tokens/app_tokens.dart));
  - `AppSpacing`, `AppRadius`, `AppMotion` e `AppGlass` ([app_dimensions.dart](lib/design_system/tokens/app_dimensions.dart)).
- `AppPalette` (primitivas) não se usa nos widgets, só dentro de `AppTokens`.
- Os tokens espelham as variáveis do ficheiro Figma "Talking Hands — Design System". Muda primeiro no Figma e depois no código.
- Uma cor de texto nova obriga a acrescentar o par a `AppTokens.textPairs`: o teste de contraste exige 4.5:1.
- Componentes em `lib/design_system/components/` (lista no DESIGN_SYSTEM.md). O `AppButton` é o exemplo do padrão. Um componente novo precisa de testes e de uma entrada no catálogo (`lib/design_system/catalog/catalog_entries.dart`, rota `/dev/catalogo` só em debug).
- A Lexend não tem setas nem alguns símbolos (`→` aparece como um quadrado): não os uses em textos da interface.
- Fonte Lexend, incluída em `assets/fonts/lexend/`. Usar os estilos do `TextTheme`.
- As animações respeitam `MediaQuery.disableAnimationsOf`.

Para rever alterações visuais, usa a skill `/screens`.

## Acessibilidade

É uma app para a comunidade surda, por isso a acessibilidade é um requisito. Texto sobre vidro precisa de contraste mínimo de 4.5:1, todos os controlos precisam de etiquetas `Semantics` e os vídeos precisam de alternativas em texto. Pede a revisão ao agente `a11y-reviewer` depois de mudanças de interface.

## Conteúdo

Os vídeos e imagens dos gestos são conteúdo protegido e **nunca** entram no repositório. Usa conteúdo provisório.
