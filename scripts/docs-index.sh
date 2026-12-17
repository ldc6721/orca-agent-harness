#!/usr/bin/env bash
# Generate the tables in docs/index.md, docs/ADR/README.md and docs/wiki/README.md
# from document frontmatter. Only the lines between the two markers are rewritten,
# so running this also resolves a merge conflict inside a table.
# Usage: scripts/docs-index.sh [--check]
#   --check  change nothing; exit 1 if a table differs from the generated one
set -euo pipefail
export LC_ALL=C # same sort order on every machine

check=0
case "$#:${1-}" in
  0:) ;;
  1:--check) check=1 ;;
  *) echo "usage: scripts/docs-index.sh [--check]" >&2; exit 2 ;;
esac
cd "$(git rev-parse --show-toplevel)"

begin='<!-- docs-index:begin (scripts/docs-index.sh) -->'
end='<!-- docs-index:end -->'
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fail=0
err() { echo "$1: $2" >&2; fail=1; }

frontmatter() { awk 'NR == 1 { if ($0 != "---") exit; next } $0 == "---" { exit } { print }' "$1"; }

# Print one single-line frontmatter value without its YAML quotes and comment.
# Print nothing if the key is absent or its value continues on the next line.
field() {
  frontmatter "$1" | awk -v key="$2" -v sq="'" '
    found { if ($0 ~ /^[ \t]+[^ \t#]/) continued = 1; exit }
    index($0, key ":") == 1 {
      found = 1
      value = substr($0, length(key) + 2)
      gsub(/\t/, " ", value); sub(/^ +/, "", value)
      if (match(value, /^"([^"\\]|\\.)*"/)) {
        value = substr(value, 2, RLENGTH - 2)
        gsub(/\\\\/, "\001", value); gsub(/\\"/, "\"", value); gsub(/\001/, "\\", value)
      } else if (match(value, "^" sq "([^" sq "]|" sq sq ")*" sq)) {
        value = substr(value, 2, RLENGTH - 2)
        gsub(sq sq, sq, value)
      } else if (value ~ /^\[/) sub(/\] +#.*$/, "]", value)
      else sub(/(^| +)#.*$/, "", value)
      sub(/ +$/, "", value)
    }
    END { if (found && !continued) print value }'
}

# Print a one-line YAML list ([a, "b,c"]) as `a`, `b,c`.
code_list() {
  awk -v sq="'" '{
    s = substr($0, 2, length($0) - 2) ","
    for (i = 1; i <= length(s); i++) {
      c = substr(s, i, 1)
      if (quote != "") { if (c == quote) quote = ""; else item = item c }
      else if (c == "\"" || c == sq) quote = c
      else if (c == ",") {
        gsub(/^[ \t]+|[ \t]+$/, "", item)
        if (item != "") { printf "%s`%s`", sep, item; sep = ", " }
        item = ""
      } else item = item c
    }
  }' <<<"$1"
}

cell() { printf '%s' "${1//|/\\|}"; }

# Set the named variable to a required field, or report the document.
need() {
  local value
  value=$(field "$2" "$3")
  [[ $value =~ $4 ]] || err "$2" "frontmatter field $3 is missing or not valid: '$value'"
  printf -v "$1" '%s' "$value"
}

documents() {
  local f
  for f in "docs/$1"/*.md; do
    [[ -e $f && $f != */README.md ]] || continue
    if grep -qE '^(<<<<<<<|>>>>>>>)( |$)' "$f"; then
      err "$f" "resolve the conflict in the document first"
    fi
    files+=("$f")
  done
}

: >"$tmp/adr-rows"
: >"$tmp/wiki-rows"
: >"$tmp/wiki-index-rows"

# need() assigns these with printf -v.
kind='' summary='' paths='' title='' date='' by=''
files=()
documents wiki
for f in "${files[@]}"; do
  base=${f##*/}
  need kind "$f" kind '^[a-z]+$'
  need summary "$f" summary '^[^|>]'
  need paths "$f" paths '^\[.*\]$'
  summary=$(cell "$summary")
  echo "| [${base%.md}]($base) | $kind | $summary | $(cell "$(code_list "$paths")") |" >>"$tmp/wiki-rows"
  echo "| [wiki/$base](wiki/$base) | wiki | $summary |" >>"$tmp/wiki-index-rows"
done

files=()
documents ADR
for f in "${files[@]}"; do
  base=${f##*/}
  need title "$f" title '^[^|>]'
  need date "$f" date '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
  need by "$f" superseded_by '^[A-Za-z0-9-]+$'
  title=$(cell "$title")
  replaced=' (대체됨)'
  [[ $by != null ]] || { by=; replaced=; }
  # Sort keys first, then the rows for the two tables.
  printf '%s\t%s\t%s\t%s\n' "$date" "$base" \
    "| [${base%.md}]($base) | $title | $date |${by:+ $by} |" \
    "| [ADR/$base](ADR/$base) | ADR | $title$replaced |" >>"$tmp/adr-rows"
done
sort -t $'\t' -k1,1 -k2,2 "$tmp/adr-rows" -o "$tmp/adr-rows"

{
  printf '| 문서 | 종류 | 요약 |\n|---|---|---|\n'
  cat "$tmp/wiki-index-rows"
  cut -f4 "$tmp/adr-rows"
} >"$tmp/index.table"
{
  printf '| 문서 | 결정 | 날짜 | 대체됨 |\n|---|---|---|---|\n'
  cut -f3 "$tmp/adr-rows"
} >"$tmp/adr.table"
{
  printf '| 문서 | 종류 | 내용 | paths |\n|---|---|---|---|\n'
  cat "$tmp/wiki-rows"
} >"$tmp/wiki.table"

# Build the new content of one index file from its text outside the markers.
render() {
  local target=$1 table=$2 out=$3 first last
  [[ -f $target ]] || { err "$target" "missing"; return; }
  first=$(grep -nxF -- "$begin" "$target" | cut -d: -f1) || true
  last=$(grep -nxF -- "$end" "$target" | cut -d: -f1) || true
  if [[ ! $first =~ ^[0-9]+$ || ! $last =~ ^[0-9]+$ ]] || ((first >= last)); then
    err "$target" "needs exactly one '$begin' line and one '$end' line after it"
    return
  fi
  head -n "$first" "$target" >"$out"
  tail -n "+$last" "$target" >"$out.tail"
  if grep -qE '^(<<<<<<<|>>>>>>>)( |$)' "$out" "$out.tail"; then
    err "$target" "resolve the conflict outside the generated table first"
    return
  fi
  cat "$table" "$out.tail" >>"$out"
}

targets=(docs/index.md docs/ADR/README.md docs/wiki/README.md)
tables=(index adr wiki)
for i in "${!targets[@]}"; do
  render "${targets[i]}" "$tmp/${tables[i]}.table" "$tmp/${tables[i]}.new"
done
[[ $fail == 0 ]] || { echo "docs index not generated" >&2; exit 1; }

for i in "${!targets[@]}"; do
  new="$tmp/${tables[i]}.new"
  cmp -s "${targets[i]}" "$new" && continue
  if [[ $check == 1 ]]; then
    diff -u --label "${targets[i]}" --label generated "${targets[i]}" "$new" >&2 || true
    fail=1
  else
    cat "$new" >"${targets[i]}"
    echo "updated ${targets[i]}"
  fi
done
if [[ $fail == 1 ]]; then
  echo "docs index is out of date. Run: scripts/docs-index.sh" >&2
  exit 1
fi
echo "docs index ok"
