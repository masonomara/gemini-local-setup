#!/bin/bash
# usage: do.sh <card.md> [card.md ...]   (run from a feature worktree; add & to background it)
# Runs each card with the local model on the current branch, in order.
# Stops at the first card that doesn't end in RESULT: DONE with a clean tree.
set -uo pipefail
[ $# -gt 0 ] || { echo "usage: do.sh <card.md> [card.md ...]" >&2; exit 2; }
[ -z "$(git status --porcelain)" ] || { echo "Uncommitted changes: commit or stash them first." >&2; exit 2; }
mkdir -p ~/do-logs
for card in "$@"; do
  card=$(cd "$(dirname "$card")" && pwd)/$(basename "$card")
  id=$(basename "$card" .md); log=~/do-logs/$id.log
  before=$(git rev-parse HEAD); start=$(date +%s)
  OPENCODE_DISABLE_CLAUDE_CODE=1 OPENCODE_DISABLE_CLAUDE_CODE_PROMPT=1 \
    opencode run --model omlx/qwen35-think --auto \
    "Do the task in $card. Its card id is $id." > "$log" 2>&1
  mins=$(( ($(date +%s) - start) / 60 ))
  result=$(grep -m1 -oE 'RESULT: (DONE|BLOCKED)' "$log" || echo "RESULT: none")
  { echo; echo "--- do.sh: $result, $mins min"; git log --oneline "$before"..HEAD; git status --short; } >> "$log"
  osascript -e "display notification \"$result ($mins min)\" with title \"do.sh $id\"" 2>/dev/null || true
  echo "$id: $result, $mins min"
  [ "$result" = "RESULT: DONE" ] && [ -z "$(git status --porcelain)" ] || { echo "Stopped. See $log" >&2; exit 1; }
done
