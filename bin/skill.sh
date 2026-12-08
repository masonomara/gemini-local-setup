#!/bin/bash
# usage: skill.sh
# Builds ~/Desktop/build-planner/, the folder you upload to Gemini as the build-planner skill:
# SKILL.md plus the docs rules and templates as reference files. Rerun after every kit change,
# then use Skill actions > Replace skill with the new folder.
set -euo pipefail
kit=$(cd "$(dirname "$(readlink "$0" || echo "$0")")/.." && pwd)
out="$HOME/Desktop/build-planner"
rm -rf "$out"; mkdir -p "$out"
cp "$kit/gemini/build-planner/SKILL.md" "$out/SKILL.md"
cp "$kit/docs/README.md" "$out/docs-readme.md"
cp "$kit/docs/templates/goal-template.md" "$kit/docs/templates/task-card.md" "$out/"
echo "$out  ($(ls "$out" | tr '\n' ' '))"
