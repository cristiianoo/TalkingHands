# Talking Hands

Aplicação móvel para aprender **Língua Gestual Portuguesa (LGP)**.
Reescrita completa, em Flutter, do projeto original de PAP (2024, feito em FlutterFlow).

## Objetivos

- **Gestuário offline**: letras, números e palavras, com pesquisa e categorias, a funcionar sem internet.
- **Aprendizagem com repetição espaçada**: os gestos que erras voltam a aparecer mais vezes.
- **Palavra do dia**: um gesto novo por dia, com notificação opcional.
- **Sem conta obrigatória**: tudo funciona offline e sem registo. Criar conta é opcional e desbloqueia os amigos e a sincronização do progresso.
- **Aprender com amigos**: adicionar amigos por código ou link, ver a sequência de dias e o progresso deles, e uma classificação semanal.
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
| Conta e amigos | Supabase (Auth + Postgres) | Regras de acesso por linha (RLS): cada pessoa só vê os dados dos seus amigos |

## Roadmap

Legenda: 🧑 escrito pelo Cristiano · 🤖 escrito pelo Claude · 🤝 juntos

- [x] **Fase 0 – Fundações**: projeto Flutter, lint, CI, navegação e visual inspirado no iOS 26
- [x] **Design system**
  - [x] 🤝 Identidade nova: **DeafSpace** (vídeo sobre uma "parede" verde-azulada que contrasta com qualquer tom de pele; interface mate; a cor quente é a "luz" da ação principal)
  - [x] 🤖 Tokens: variáveis no Figma, `AppTokens`, `contrastRatio`, dimensões, Lexend e widgets sem números fixos ([DESIGN_SYSTEM.md](DESIGN_SYSTEM.md)). Ficou com o Claude a pedido do Cristiano; as tarefas 🧑 seguintes mantêm-se
  - [x] 🤖 `AppButton`: exemplo do padrão para os outros componentes
  - [x] 🤖 `AppCard`, `AppChip`, `ProgressBar`, `AnswerOption`, `EmptyState`, `StreakBadge`, `SearchField`, `VideoFrame`
  - [x] 🤖 Catálogo em `/dev/catalogo` (só em debug), com uma entrada por componente
- [x] **Fase 1 – Dados** 🤖: esquema Drift e migrações, `normalizeForSearch()`, validação e importação do pacote JSON de conteúdo

> O resto do design system e a Fase 1 estavam marcados 🧑, mas ficaram com o Claude a pedido do Cristiano. Daqui para a frente, as marcas 🧑 mantêm-se.
- [ ] **Fase 2 – Gestuário + favoritos**: 🤖 componente de vídeo e rota de detalhe · 🧑 lista, pesquisa, filtros e favoritos
- [ ] **Fase 3 – Aprender**: 🤖 fluxo da lição · 🧑 repetição espaçada (SM-2), exercícios nos 2 sentidos, ecrã de exercício
- [ ] **Fase 4 – Progresso + palavra do dia**: 🤖 guardar definições, notificações · 🧑 palavra do dia, sequência de dias, ecrã de progresso
- [ ] **Fase 5 – Conta e amigos** (opcional para quem usa a app)
  - [ ] 🤖 Projeto Supabase, esquema SQL e regras RLS, login e apagar conta (exigido pelas lojas)
  - [ ] 🤖 Sincronizar o progresso entre o Drift e o Supabase
  - [ ] 🧑 Ecrãs de login e de conta
  - [ ] 🧑 Códigos de amigo (gerar, validar) e link de convite; lista de amigos com sequência e progresso
  - [ ] 🧑 Pontos e classificação semanal (o que dá pontos, quando a semana recomeça) e o ecrã da classificação
  - [ ] 🤝 Privacidade: que dados saem do dispositivo, idade mínima e política de privacidade
- [ ] **Fase 6 – Publicação** 🤝: ícone, capturas, política de privacidade, Play Store

### O que muda em relação à PAP

- Os níveis fixos de 3 perguntas passam a lições com repetição espaçada.
- Exercícios nos dois sentidos: vídeo → palavra e palavra → vídeo.
- Novos: favoritos, sequência de dias, estatísticas e conta opcional com amigos e classificação semanal.
- A palavra do dia passa a um único cartão (sem os separadores dia/mês/dia da semana).
- Um só ecrã de boas-vindas em vez de 4 ecrãs de introdução.
- Nova identidade visual, com um design system documentado no Figma.

## Conteúdo

Os vídeos e imagens dos gestos são conteúdos protegidos e **não** fazem parte deste repositório.
Durante o desenvolvimento usam-se conteúdos provisórios.
