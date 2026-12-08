#!/bin/bash
# usage: save-doc.sh <topic>-<type>   e.g. save-doc.sh themes-plan
# Writes the clipboard to <PLANS_DIR>/NN-<topic>-<type>.md, NN = next unused number,
# dropping Gemini's leading "save as:" line.
set -euo pipefail
slug=${1:?usage: save-doc.sh <topic>-<type>}
root=$(git rev-parse --show-toplevel); cd "$root"
plans=$(sed -nE 's/.*PLANS_DIR=([^`[:space:]]+).*/\1/p' AGENTS.md 2>/dev/null | sed -n 1p || true)
plans=${plans:-docs}; mkdir -p "$plans"
last=$(ls "$plans" | grep -oE '^[0-9]{2}' | sort -n | tail -1 || true)
nn=$(printf '%02d' $(( 10#${last:-0} + 1 )))
file="$plans/$nn-$slug.md"
pbpaste | awk 'NR == 1 && /^`?save as:/ { drop = 1; next } drop && /^[[:space:]]*$/ { next } { drop = 0; print }' > "$file"
echo "$file  ($(wc -l < "$file" | tr -d ' ') lines). Check it, then: git add $plans && git commit -m \"$nn-$slug\""
