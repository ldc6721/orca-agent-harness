#!/usr/bin/env bash
# Check docs/ against the AGENTS.md document rules:
#   file name <KEY>-<kebab-subject>.md, required frontmatter fields, issue == KEY,
#   and every document listed in docs/index.md and its folder README.md.
# Usage: scripts/check-docs.sh [docs-dir]   (default: docs)
set -euo pipefail

docs=${1:-docs}
fail=0
err() { echo "$1: $2" >&2; fail=1; }

for f in "$docs/index.md" "$docs/ADR/README.md" "$docs/wiki/README.md"; do
  [ -f "$f" ] || err "$f" "missing"
done

# Print the value of one top-level frontmatter key, or nothing.
field() {
  awk -v key="$2" '
    NR == 1 { if ($0 != "---") exit; next }
    $0 == "---" { exit }
    index($0, key ":") == 1 { sub("^" key ":[ ]*", ""); print; exit }' "$1"
}

check_dir() {
  local dir=$1; shift
  local required=("$@") f base key v
  for f in "$docs/$dir"/*.md; do
    [ -e "$f" ] || continue
    base=$(basename "$f")
    [ "$base" != README.md ] || continue
    if [[ ! $base =~ ^([0-9]+|[A-Z][A-Z0-9]*)-[a-z0-9]+(-[a-z0-9]+)*\.md$ ]]; then
      err "$f" "name must be <KEY>-<kebab-subject>.md (KEY: issue number or uppercase like INTERNAL)"
      continue
    fi
    key=${BASH_REMATCH[1]}
    [ "$(head -1 "$f")" = "---" ] || { err "$f" "no frontmatter"; continue; }
    for k in "${required[@]}"; do
      [ -n "$(field "$f" "$k")" ] || err "$f" "missing frontmatter field: $k"
    done
    v=$(field "$f" issue | tr -d "\"'")
    [ -z "$v" ] || [ "$v" = "$key" ] || err "$f" "issue: $v does not match file key $key"
    grep -q "$dir/$base" "$docs/index.md" 2>/dev/null || err "$f" "not listed in $docs/index.md"
    grep -q "($base)" "$docs/$dir/README.md" 2>/dev/null || err "$f" "not listed in $docs/$dir/README.md"
  done
}

check_dir wiki title issue kind paths updated sources
check_dir ADR title issue date supersedes superseded_by

# kind is a closed set.
for f in "$docs"/wiki/*.md; do
  [ -e "$f" ] && [ "$(basename "$f")" != README.md ] || continue
  case "$(field "$f" kind)" in
    architecture|rule|pattern|guide) ;;
    *) err "$f" "kind must be architecture | rule | pattern | guide" ;;
  esac
done

[ "$fail" = 0 ] && echo "docs ok"
exit "$fail"
