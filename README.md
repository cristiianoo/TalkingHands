# Talking Hands

Aplicação móvel para aprender **Língua Gestual Portuguesa (LGP)**.
Reescrita completa, em Flutter, do projeto original de PAP (2024, feito em FlutterFlow).

## Objetivos

- **Gestuário offline**: letras, números e palavras, com pesquisa e categorias, a funcionar sem internet.
- **Aprendizagem com repetição espaçada**: os gestos que erras voltam a aparecer mais vezes.
- **Palavra do dia**: um gesto novo por dia, com notificação opcional.
- **Sem conta obrigatória**: o progresso fica no dispositivo; a sincronização na nuvem é opcional e fica para mais tarde.
- **Acessibilidade em primeiro lugar**: vídeos em ciclo e em câmara lenta, legendas, contraste e tamanhos de letra adequados.

## Stack

| Camada | Escolha | Porquê |
|---|---|---|
| UI | Flutter + design system próprio ([DeafSpace](DESIGN_SYSTEM.md)) | Android e iOS a partir do mesmo código |
| Estado | Riverpod | Testável e sem `BuildContext` na lógica |
| Navegação | go_router | Deep links (por exemplo, `/gesto/amarelo`) |
| Dados locais | Drift (SQLite) | Pesquisa rápida, funciona offline, migrações |
| Conteúdo | Pacote JSON + vídeos | Os conteúdos ficam separados do código e podem ser atualizados sem nova versão |
| Vídeo | video_player | Reprodução em ciclo e controlo de velocidade |

## Roadmap

Legenda: 🧑 escrito pelo Cristiano · 🤖 escrito pelo Claude · 🤝 juntos

- [x] **Fase 0 – Fundações**: projeto Flutter, lint, CI, navegação e visual inspirado no iOS 26
- [ ] **Design system**
  - [x] 🤝 Identidade nova: **DeafSpace** (vídeo sobre uma "parede" verde-azulada que contrasta com qualquer tom de pele; interface mate; a cor quente é a "luz" da ação principal)
  - [x] 🤖 Tokens: variáveis no Figma, `AppTokens`, `contrastRatio`, dimensões, Lexend e widgets sem números fixos ([DESIGN_SYSTEM.md](DESIGN_SYSTEM.md)). Ficou com o Claude a pedido do Cristiano; as tarefas 🧑 seguintes mantêm-se
  - [ ] 🤖 `AppButton` (exemplo do padrão), `SearchField`, `VideoFrame` · 🧑 `AppCard`, `AppChip`, `ProgressBar`, `AnswerOption`, `EmptyState`, `StreakBadge`
  - [ ] 🤖 Catálogo em `/dev/catalogo` (só em debug) · 🧑 entrada no catálogo para cada componente
- [ ] **Fase 1 – Dados**: 🤖 esquema Drift e migrações · 🧑 `normalizeForSearch()` e leitura do JSON de conteúdo
- [ ] **Fase 2 – Gestuário + favoritos**: 🤖 componente de vídeo e rota de detalhe · 🧑 lista, pesquisa, filtros e favoritos
- [ ] **Fase 3 – Aprender**: 🤖 fluxo da lição · 🧑 repetição espaçada (SM-2), exercícios nos 2 sentidos, ecrã de exercício
- [ ] **Fase 4 – Progresso + palavra do dia**: 🤖 guardar definições, notificações · 🧑 palavra do dia, sequência de dias, ecrã de progresso
- [ ] **Fase 5 – Publicação** 🤝: ícone, capturas, política de privacidade, Play Store

### O que muda em relação à PAP

- Os níveis fixos de 3 perguntas passam a lições com repetição espaçada.
- Exercícios nos dois sentidos: vídeo → palavra e palavra → vídeo.
- Novos: favoritos, sequência de dias e estatísticas.
- A palavra do dia passa a um único cartão (sem os separadores dia/mês/dia da semana).
- Um só ecrã de boas-vindas em vez de 4 ecrãs de introdução.
- Nova identidade visual, com um design system documentado no Figma.

## Conteúdo

Os vídeos e imagens dos gestos são conteúdos protegidos e **não** fazem parte deste repositório.
Durante o desenvolvimento usam-se conteúdos provisórios.
