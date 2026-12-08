#!/bin/bash
# usage: pack.sh <name> [file or folder ...]   (run from the repo root)
# Writes ~/Desktop/<name>-pack.md: one upload with the context Gemini needs.
set -euo pipefail
name=${1:?usage: pack.sh <name> [file or folder ...]}; shift
root=$(git rev-parse --show-toplevel); cd "$root"
out="$HOME/Desktop/$name-pack.md"
plans=$(sed -nE 's/.*PLANS_DIR=([^`[:space:]]+).*/\1/p' AGENTS.md 2>/dev/null | sed -n 1p || true)
plans=${plans:-docs}
emit() {  # emit <path>: one fenced file, skipping binaries
  grep -Iq . "$1" 2>/dev/null || { echo "skipped (binary or empty): $1" >&2; return; }
  printf '\n## File: %s\n\n````\n' "$1"; cat "$1"; printf '\n````\n'
}
{
  echo "# Context pack: $name"
  echo "Repo $(basename "$root"), branch $(git branch --show-current), commit $(git rev-parse --short HEAD)"
  printf '\n## Repo file tree\n\n```\n'
  git ls-files | grep -vE '(^|/)(node_modules|dist|build|Pods|vendor)/' | sed -n '1,3000p'
  printf '```\n\n## Docs (%s/)\n\n```\n' "$plans"; ls "$plans" 2>/dev/null || true; printf '```\n'
  for f in AGENTS.md "$plans/templates/task-card.md"; do if [ -f "$f" ]; then emit "$f"; fi; done
  for p in "$@"; do
    if [ -d "$p" ]; then git ls-files "$p" | while read -r f; do emit "$f"; done
    elif [ -f "$p" ]; then emit "$p"
    else echo "not found: $p" >&2; fi
  done
} > "$out"
echo "$out  ($(wc -c < "$out" | tr -d ' ') bytes)"
