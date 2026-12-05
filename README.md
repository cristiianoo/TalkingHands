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
| UI | Flutter + Material 3 | Android e iOS a partir do mesmo código |
| Estado | Riverpod | Testável e sem `BuildContext` na lógica |
| Navegação | go_router | Deep links (por exemplo, `/gesto/amarelo`) |
| Dados locais | Drift (SQLite) | Pesquisa rápida, funciona offline, migrações |
| Conteúdo | Pacote JSON + vídeos | Os conteúdos ficam separados do código e podem ser atualizados sem nova versão |
| Vídeo | video_player | Reprodução em ciclo e controlo de velocidade |

## Roadmap

- [x] **Fase 0 – Fundações**: projeto Flutter, lint, CI (GitHub Actions), estrutura de pastas
- [ ] **Fase 1 – Modelo de dados**: `Sign`, `Category`, `Media`; importação de um pacote JSON de exemplo
- [ ] **Fase 2 – Gestuário**: listas, pesquisa sem acentos ("mae" encontra "mãe"), filtros, ecrã de detalhe com vídeo
- [ ] **Fase 3 – Aprender**: lições, exercícios (vídeo → palavra, palavra → vídeo), algoritmo de repetição espaçada
- [ ] **Fase 4 – Polimento**: onboarding, tema claro/escuro, palavra do dia, ecrã sobre a LGP e créditos
- [ ] **Fase 5 – Publicação**: ícone, capturas de ecrã, política de privacidade, Play Store

## Conteúdo

Os vídeos e imagens dos gestos são conteúdos protegidos e **não** fazem parte deste repositório.
Durante o desenvolvimento usam-se conteúdos provisórios.
