#!/usr/bin/env bash
# GIT_SEQUENCE_EDITOR for `git rebase -i --update-refs`. Drops every update-ref
# line whose ref is not listed in the file named by STACK_REFS_FILE, so the
# rebase moves stack branches only. STACK_REFS_FILE has one full ref per line.
set -euo pipefail
: "${STACK_REFS_FILE:?set STACK_REFS_FILE to a file of stack refs}"

todo=$1
filtered=$(mktemp)
while IFS= read -r line; do
  if [[ $line == "update-ref "* ]] && ! grep -qxF -- "${line#update-ref }" "$STACK_REFS_FILE"; then
    continue
  fi
  printf '%s\n' "$line" >> "$filtered"
done < "$todo"
mv "$filtered" "$todo"
