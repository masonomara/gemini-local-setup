#!/bin/bash
# usage: cards.sh <plans folder>/NN-<feature>-plan.md
# Splits every "## Task ..." section into ~/do-cards/<plan>-NN.md, in order.
# A card ends at the next # or ## heading outside a code fence.
set -euo pipefail
plan=${1:?usage: cards.sh <plan file>}; base=$(basename "$plan" .md)
mkdir -p ~/do-cards; rm -f ~/do-cards/"$base"-[0-9][0-9].md
awk -v dir="$HOME/do-cards" -v base="$base" '
  /^(```|~~~)/ { fence = !fence }
  !fence && /^## Task / { if (f) close(f); n++; f = sprintf("%s/%s-%02d.md", dir, base, n); print > f; next }
  !fence && /^#{1,2} / { if (f) close(f); f = "" }
  f { print > f }
' "$plan"
ls ~/do-cards/"$base"-*.md 2>/dev/null || { echo "No '## Task' sections found in $plan" >&2; exit 1; }
