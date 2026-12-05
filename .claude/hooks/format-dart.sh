#!/usr/bin/env bash
# PostToolUse: formata ficheiros .dart depois de o Claude os editar,
# para a CI (dart format --set-exit-if-changed) nunca falhar por formatação.
file=$(jq -r '.tool_input.file_path // empty')

case "$file" in
  *.g.dart) ;;  # gerados pelo build_runner: não mexer
  *.dart)
    dart="$HOME/development/flutter/bin/dart"
    [ -x "$dart" ] || dart=dart
    "$dart" format "$file" >/dev/null 2>&1
    ;;
esac
exit 0
