#!/usr/bin/env bash
# Collect raw facts for docs/vmodel/CODEMAP.md with standard tools.
# Deterministic and cheap: the cartographer writes the map from these files
# instead of reading the whole repo.
# Usage: codemap-collect.sh [repo_root] [out_dir]
set -uo pipefail

ROOT="${1:-.}"
OUT="${2:-docs/vmodel/codemap-raw}"
cd "$ROOT" || { echo "no such directory: $ROOT"; exit 1; }
mkdir -p "$OUT"
have() { command -v "$1" >/dev/null 2>&1; }

git rev-parse --short HEAD > "$OUT/commit.txt" 2>/dev/null || echo "not a git repo" > "$OUT/commit.txt"
git ls-files > "$OUT/files.txt" 2>/dev/null || find . -type f -not -path './.git/*' | sed 's|^\./||' > "$OUT/files.txt"

# Files per directory, two levels deep
awk -F/ '{ if (NF > 2) print $1 "/" $2; else if (NF == 2) print $1; else print "." }' "$OUT/files.txt" \
  | sort | uniq -c | sort -rn > "$OUT/dirs.txt"

# Lines of code per language
if have tokei; then
  tokei --sort code > "$OUT/loc.txt" 2>&1
elif have cloc; then
  cloc --vcs=git --quiet > "$OUT/loc.txt" 2>&1
else
  awk -F. 'NF > 1 { print $NF }' "$OUT/files.txt" | sort | uniq -c | sort -rn > "$OUT/loc.txt"
fi

# Change frequency over 12 months (hot spots = churn x complexity)
git log --since="12 months ago" --format= --name-only 2>/dev/null \
  | grep -v '^$' | sort | uniq -c | sort -rn | head -100 > "$OUT/churn.txt"

# Functions above cyclomatic complexity 10 (lizard covers most languages)
if have lizard; then lizard -w -C 10 . > "$OUT/complexity.txt" 2>/dev/null; fi

# Symbol index (universal-ctags)
if have ctags; then
  ctags -R --output-format=json --fields=+n -f "$OUT/tags.json" . 2>/dev/null \
    || ctags -R --fields=+n -f "$OUT/tags" . 2>/dev/null
fi

# Manifests and lockfiles (stack and versions)
grep -E '(^|/)(package\.json|pnpm-lock\.yaml|yarn\.lock|package-lock\.json|pyproject\.toml|requirements[^/]*\.txt|poetry\.lock|uv\.lock|go\.mod|Cargo\.toml|Cargo\.lock|build\.gradle(\.kts)?|settings\.gradle(\.kts)?|gradle/libs\.versions\.toml|pom\.xml|Package\.swift|Podfile|pubspec\.yaml|Gemfile|composer\.json|CMakeLists\.txt|docker-compose[^/]*\.ya?ml|compose\.ya?ml|Dockerfile)$' \
  "$OUT/files.txt" > "$OUT/manifests.txt"

# Likely entry points and contracts
grep -E '(^|/)(main\.[a-z]+|index\.[jt]sx?|app\.[a-z]+|server\.[a-z]+|manage\.py|AndroidManifest\.xml|Info\.plist|[^/]*\.proto|openapi[^/]*\.(ya?ml|json)|swagger[^/]*\.(ya?ml|json)|asyncapi[^/]*\.(ya?ml|json)|schema\.(graphql|prisma|sql))$' \
  "$OUT/files.txt" > "$OUT/entrypoints.txt"

# Migrations, SQL and pipelines
grep -Ei '(migrations?/|\.sql$|dags?/|dbt_project\.yml$)' "$OUT/files.txt" > "$OUT/data-files.txt"

# Tests
grep -Ei '(^|/)(tests?|__tests__|spec|androidTest)/|(_test|\.test|\.spec|Tests?)\.[a-z]+$' "$OUT/files.txt" > "$OUT/tests.txt"

missing=""
for t in tokei lizard ctags; do have "$t" || missing="$missing $t"; done
echo "codemap raw data in $OUT: $(wc -l < "$OUT/files.txt" | tr -d ' ') files, commit $(cat "$OUT/commit.txt")"
if [ -n "$missing" ]; then
  echo "optional tools not found:$missing (pip install lizard; install universal-ctags and tokei for richer data)"
fi
exit 0
