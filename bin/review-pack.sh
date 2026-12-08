#!/bin/bash
# usage: review-pack.sh <card-or-plan.md> <base-commit>   (run from the worktree the work ran in)
# Writes ~/Desktop/review-<id>.md: the card or plan, the local model's report, the commits and the diff.
set -euo pipefail
card=${1:?usage: review-pack.sh <card-or-plan.md> <base-commit>}; base=${2:?base commit}
id=$(basename "$card" .md); out="$HOME/Desktop/review-$id.md"
{
  echo "# Review pack: $id"
  printf '\n## Card or plan\n\n````\n'; cat "$card"; printf '\n````\n'
  printf '\n## Local model report\n\n```\n'; grep -A6 '^RESULT:' ~/do-logs/"$id".log 2>/dev/null || echo "(none)"; printf '```\n'
  printf '\n## Commits\n\n```\n'; git log --oneline "$base"..HEAD; printf '```\n'
  printf '\n## Diff\n\n````diff\n'; git diff "$base"..HEAD; printf '````\n'
} > "$out"
echo "$out  ($(wc -c < "$out" | tr -d ' ') bytes)"
