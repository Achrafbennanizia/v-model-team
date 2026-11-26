#!/usr/bin/env bash
# Write Cursor copies of the V-model agents into .cursor/agents/.
# Same prompts; the model line becomes "inherit" because Cursor's model names
# differ from Claude Code's. Cursor prefers .cursor/agents/ over .claude/agents/.
# Usage: make-cursor-agents.sh [root]   (root holds .claude/agents/; use ~ for user-level agents)
set -euo pipefail

ROOT="${1:-.}"
SRC="$ROOT/.claude/agents"
DST="$ROOT/.cursor/agents"
mkdir -p "$DST"

count=0
for file in "$SRC"/vm-*.md; do
  [ -e "$file" ] || { echo "no vm-*.md agents in $SRC"; exit 1; }
  awk 'BEGIN { fm = 0 }
       /^---$/ { fm++ }
       { if (fm == 1 && $0 ~ /^model:/) print "model: inherit"; else print }' \
    "$file" > "$DST/$(basename "$file")"
  count=$((count + 1))
done
echo "wrote $count Cursor agents to $DST (model: inherit; set a model per file if you want one)"
