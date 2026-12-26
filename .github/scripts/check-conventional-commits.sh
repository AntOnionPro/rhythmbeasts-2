#!/usr/bin/env bash
# Reads one commit subject per line from stdin and fails if any of them
# does not follow Conventional Commits: type(optional-scope)!: description
set -euo pipefail

types='feat|fix|refactor|perf|test|ci|docs|chore|build|style|revert'
pattern="^(${types})(\([a-z0-9._/-]+\))?!?: [^[:space:]].*$"
failed=0

while IFS= read -r subject || [[ -n "$subject" ]]; do
  if [[ "$subject" =~ $pattern ]]; then
    printf 'OK     %s\n' "$subject"
  else
    printf 'ERROR  %s\n' "$subject"
    failed=1
  fi
done

if (( failed )); then
  printf '\nFormato esperado: tipo(alcance opcional): descripción\n'
  printf 'Tipos: %s\n' "${types//|/, }"
  printf 'Ejemplo: feat(audio): añadir calibración de latencia\n'
fi
exit "$failed"
