# Design system: DeafSpace

O Talking Hands ensina uma língua que se **vê**. O design system parte daí: a interface serve o vídeo do gesto e sai do caminho.

A identidade baseia-se nas [diretrizes DeafSpace](https://gallaudet.edu/campus-design-and-planning/deafspace/) da Universidade Gallaudet, criadas para espaços pensados por e para pessoas surdas.

- **Fonte de verdade visual:** Figma, ficheiro [Talking Hands — Design System](https://www.figma.com/design/rgqjXA7nFPpeq37sbqy2kQ). A página *Identidade* tem a direção escolhida; o painel de variáveis tem os tokens; a página *Componentes* tem os componentes com as variantes do código (ligados às variáveis, cada um com o nome do ficheiro Dart na descrição) e uma folha de revisão em claro e escuro.
- **Fonte de verdade no código:** [`lib/design_system/`](lib/design_system/).

## Princípios

1. **O vídeo é o centro.** Quem gesticula aparece sempre sobre a *parede*, um verde-azulado que contrasta com qualquer tom de pele e cansa menos a vista. Nada compete com o vídeo.
2. **Mate, sem brilho.** O DeafSpace evita o encandeamento. Por isso não há branco puro nos fundos, nem preto puro no modo escuro, nem efeito de "onda" brilhante ao tocar.
3. **Uma luz por ecrã.** A cor quente (*luz*) lembra as campainhas luminosas usadas pela comunidade surda. Marca a ação principal, e só uma por ecrã.
4. **Nunca só a cor.** Certo e errado levam sempre ícone ou texto, além da cor.
5. **Legível por teste.** Todos os pares texto/fundo cumprem a WCAG AA (4.5:1), verificado automaticamente na CI.

## Como os tokens estão organizados

```
Figma                                  Dart
─────────────────────────────────────  ──────────────────────────────────────
Primitivas (parede/500, mate/100…)  →  AppPalette.parede500, AppPalette.mate100
Cor, modos Claro e Escuro           →  AppTokens (ThemeExtension) → context.tokens
Espaçamento                         →  AppSpacing
Raio                                →  AppRadius
(só no código)                      →  AppMotion, AppGlass
```

- **Primitivas** são cores sem significado. Nunca se usam diretamente nos widgets.
- **Tokens semânticos** dizem *para que serve* a cor (`textPrimary`, `wall`). Os widgets usam apenas estes. O modo escuro é outro mapeamento dos mesmos nomes.
- No Figma, a descrição de cada variável indica o campo Dart correspondente.

```dart
final t = context.tokens;
Text('Mãe', style: TextStyle(color: t.textPrimary));
Padding(padding: const EdgeInsets.all(AppSpacing.l), child: ...);
```

## Cor

| Token | Claro | Escuro | Para que serve |
|---|---|---|---|
| `background` | `#EEF0EC` mate/100 | `#121A19` noite/900 | Fundo das páginas |
| `surface` | `#F7F8F5` mate/50 | `#1A2422` noite/800 | Cartões, listas, vidro |
| `wall` | `#4F7C78` parede/500 | `#3B5F5C` parede/600 | Fundo atrás de quem gesticula |
| `onWall` | `#FFFFFF` | `#FFFFFF` | Texto e controlos sobre a parede |
| `textPrimary` | `#1F2E2C` tinta/900 | `#E6ECEA` névoa/100 | Texto principal |
| `textSecondary` | `#4A5C59` tinta/500 | `#A9B8B5` névoa/300 | Texto de apoio |
| `primary` | `#3B5F5C` parede/600 | `#8FB3AE` parede/300 | Interação e seleção |
| `onPrimary` | `#FFFFFF` | `#121A19` | Texto sobre `primary` |
| `light` | `#F0B86E` luz/400 | `#F0B86E` luz/400 | A ação principal do ecrã |
| `onLight` | `#1F2E2C` | `#1F2E2C` | Texto sobre `light`. Nunca branco |
| `success` | `#2B7A4B` verde/600 | `#7FD1A0` verde/300 | Resposta certa |
| `danger` | `#B3261E` vermelho/700 | `#F2B8B5` vermelho/200 | Resposta errada |
| `outline` | `#C9CFC7` mate/300 | `#33423F` noite/700 | Contornos e divisórias |

O par mais apertado é `onWall` sobre `wall` no modo claro, com 4.68:1. Se mudares a parede, o teste avisa.

## Tipografia

**Lexend** em toda a app: foi desenhada para reduzir o esforço de leitura. Está incluída em [`assets/fonts/lexend/`](assets/fonts/lexend/) (licença OFL) e funciona offline.

Usa os estilos do `TextTheme` (`headlineLarge`, `titleMedium`, `bodyMedium`, `labelSmall`…), que já vêm com a Lexend e com as cores dos tokens. Os títulos de secção ficam em sentence case, sem maiúsculas forçadas.

## Espaçamento, raio, movimento e vidro

| `AppSpacing` | xs | s | m | l | xl | xxl | xxxl |
|---|---|---|---|---|---|---|---|
| px | 4 | 8 | 12 | 16 | 24 | 32 | 48 |

| `AppRadius` | Valor | Onde |
|---|---|---|
| `s` | 12 | Etiquetas e miniaturas dentro de cartões |
| `m` | 18 | Botões, campos e opções de resposta |
| `l` | 26 | Cartões, listas agrupadas e vídeo |
| `pill` | 999 | Barra flutuante e chips |

| `AppMotion` | Valor | Quando |
|---|---|---|
| `fast` | 150 ms | Trocas de estado pequenas |
| `normal` | 250 ms | Elementos a entrar ou sair |
| `emphasized` + `spring` | 420 ms, `easeOutBack` | Movimentos grandes que mostram para onde algo foi |
| `standard` | `easeOutCubic` | Curva por omissão |

Só se anima o que responde a uma ação de quem usa a app. Quando o sistema pede menos movimento (`MediaQuery.disableAnimationsOf`), as animações passam a duração zero.

`AppGlass`: desfoque 24, opacidade 0.55 na barra flutuante e 0.75 no cabeçalho (mais opaco, para o título se ler sobre qualquer conteúdo).

## Componentes

Estão em [`lib/design_system/components/`](lib/design_system/components/).

| Componente | Usar para |
|---|---|
| `AppButton` | Ações. `primary` (cor *luz*, só uma por ecrã), `secondary` (contorno) e `quiet` (só texto). Estados: desativado (`onPressed: null`) e `loading`. **É o exemplo a seguir nos componentes novos** |
| `AppCard` | Superfície mate com contorno fino. Com `onTap` passa a ser um botão |
| `AppChip` | Filtros. Selecionado = cor `primary` **e** visto |
| `ProgressBar` | Progresso de 0 a 1; o leitor de ecrã anuncia a percentagem |
| `AnswerOption` | Opção de exercício: `idle`, `correct`, `incorrect`, `faded`. Certo/errado com cor, ícone **e** texto. Aceita `media` (exercício palavra → gesto) |
| `EmptyState` | Ecrã sem conteúdo: título com o estado, mensagem com a saída, ação opcional |
| `StreakBadge` | Dias seguidos. Na cor *luz* depois de praticar; com "hoje?" enquanto não |
| `SearchField` | Pesquisa, com botão de limpar só quando há texto e sem corretor |
| `VideoFrame` | Vídeo do gesto sobre a *parede*, 4:5. `semanticLabel` obrigatório (alternativa em texto) |
| `LargeTitlePage` | Todas as páginas de topo: título grande que encolhe para uma barra de vidro |
| `GroupedSection` | Listas agrupadas com título e nota de rodapé opcionais |
| `GlassNavBar` | A barra de separadores flutuante (só no `router.dart`) |
| `Glass` | Superfícies translúcidas desfocadas |

Todos aparecem no **catálogo** (`/dev/catalogo`, só em debug, com entrada em Definições → Desenvolvimento), com troca de tema e de tamanho de texto. A skill `/screens` também o captura.

Cada componente novo:

1. usa apenas tokens, sem cores, tamanhos ou durações fixos;
2. funciona em claro, em escuro e com o texto a 200%;
3. tem etiquetas `Semantics` e alvos de toque de 48 dp ou mais;
4. tem testes e uma entrada em [`catalog_entries.dart`](lib/design_system/catalog/catalog_entries.dart).

## Acrescentar ou mudar um token

1. Muda-o primeiro no Figma (a variável e a descrição com o nome Dart).
2. Espelha-o em `AppPalette` e/ou `AppTokens`. Um campo novo em `AppTokens` precisa também de `copyWith` e `lerp`.
3. Se for uma cor de texto, acrescenta o par a `AppTokens.textPairs`.
4. Corre `flutter test test/design_system/`.
