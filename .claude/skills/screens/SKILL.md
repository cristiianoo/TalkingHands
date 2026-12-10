---
name: screens
description: Renderiza os ecrãs do Talking Hands em PNG (modo claro e escuro, tamanho iPhone, fontes reais) para rever alterações visuais. Usar depois de mexer em widgets, temas ou layout, ou quando o utilizador pedir para ver a app.
---

# /screens: pré-visualização da interface

Gera capturas de cada separador da app (estado inicial e depois de deslizar a página, para se ver o efeito de vidro), em modo claro e escuro, e mostra-as.

Também captura o **catálogo do design system** (`/dev/catalogo`) em claro e escuro, com o texto a 1× e a 2×: ficheiros `catalogo_<modo>_<escala>_<n>.png`, um por ecrã de altura. Para ver só o catálogo, corre com `--plain-name catálogo`.

## Passos

1. Escolhe uma pasta de saída **fora do repositório**: a scratchpad da sessão ou, se não existir, `mktemp -d`. Guarda-a em `OUT`.
2. Copia o modelo para a pasta de testes:
   `cp .claude/skills/screens/screens_test.dart.template test/zz_screens_test.dart`
3. Se a tarefa acrescentou separadores ou mudou etiquetas na `GlassNavBar`, atualiza o mapa `_tabs` na cópia, não no modelo.
4. Corre:
   ```bash
   ~/development/flutter/bin/flutter test test/zz_screens_test.dart \
     --update-goldens --dart-define=SCREENS_OUT="$OUT"
   ```
5. **Apaga sempre** `test/zz_screens_test.dart`, mesmo que o passo 4 falhe. Nunca o incluas num commit.
6. Abre os PNG com a ferramenta Read e analisa-os: alinhamento, contraste do texto sobre o vidro, espaço por trás da barra flutuante, consistência entre claro e escuro. No catálogo a 2×, procura texto cortado ou sobreposto.
7. Diz ao utilizador o caminho completo dos ficheiros.

## Limitações a referir

- O motor de testes **não desenha o desfoque nem as sombras desfocadas** como num dispositivo. O vidro parece mais opaco e as sombras mais duras do que na realidade.
- As capturas usam a Lexend da app (carregada de `assets/fonts`), tal como no dispositivo.
- Para validar o aspeto real, usa `flutter run -d linux` ou o servidor MCP `dart` (hot reload e inspetor de widgets).
