#!/usr/bin/env bash
# Copy the V-model skill, agents and Cursor rules into a repo. Existing files are kept.
# Usage: install.sh <repo-root>
set -euo pipefail

DEST="${1:?usage: install.sh <repo-root>}"
HERE="$(cd "$(dirname "$0")" && pwd)"
[ -d "$DEST" ] || { echo "no such directory: $DEST"; exit 1; }

# source in this repo -> destination in the target repo
for pair in plugins/v-model-team/skills/v-model-engineering:.claude/skills/v-model-engineering \
            plugins/v-model-team/agents:.claude/agents cursor/agents:.cursor/agents cursor/rules:.cursor/rules; do
  src="${pair%%:*}"; dir="${pair#*:}"
  mkdir -p "$DEST/$dir"
  (cd "$HERE/$src" && find . -type f) | while read -r file; do
    target="$DEST/$dir/${file#./}"
    mkdir -p "$(dirname "$target")"
    if [ -e "$target" ]; then
      echo "kept existing $dir/${file#./}"
    else
      cp "$HERE/$src/${file#./}" "$target"
    fi
  done
done
chmod +x "$DEST"/.claude/skills/v-model-engineering/scripts/*.sh "$DEST"/.claude/skills/v-model-engineering/scripts/*.py
echo "installed into $DEST. Add CLAUDE.snippet.md to the repo's CLAUDE.md."
