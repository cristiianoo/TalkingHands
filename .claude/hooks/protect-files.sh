#!/usr/bin/env bash
# PreToolUse: impede edições manuais a ficheiros que são geridos por ferramentas.
# Exit 2 bloqueia a edição e mostra a mensagem (stderr) ao Claude.
file=$(jq -r '.tool_input.file_path // empty')

case "$file" in
  */pubspec.lock)
    echo "pubspec.lock é gerido pelo pub: usa 'flutter pub add/remove/upgrade'." >&2
    exit 2
    ;;
  *.g.dart)
    echo "Ficheiro gerado: altera a fonte e corre 'dart run build_runner build -d'." >&2
    exit 2
    ;;
esac
exit 0
