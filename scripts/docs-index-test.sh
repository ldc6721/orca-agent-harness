#!/usr/bin/env bash
# Regression cases for scripts/docs-index.sh. Called by scripts/verify.sh.
# Every case runs in a temporary Git repository with its own documents.
set -euo pipefail
root=$(git rev-parse --show-toplevel)
gen="$root/scripts/docs-index.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
git init -q --initial-branch=main "$tmp/repo"
cd "$tmp/repo"
git config user.name Test
git config user.email test@example.invalid
git config commit.gpgsign false
git config core.hooksPath /dev/null

die() { echo "FAIL docs-index: $1" >&2; cat "$tmp/log" >&2; exit 1; }
ok() { echo "ok   docs-index: $1"; }
commit() { git add -A && git commit -qm "$1"; }
snapshot() { find docs -type f -exec sha256sum {} + | sort; }
# row_count <file> <text>: how many lines contain the text
row_count() { grep -cF -- "$2" "$1" || true; }

adr() { # <name> <date> <title> [superseded_by]
  printf -- '---\ntitle: %s\nissue: "%s"\ndate: %s\nsupersedes: []\nsuperseded_by: %s\n---\n' \
    "$3" "${1%%-*}" "$2" "${4:-null}" >"docs/ADR/$1.md"
}
wiki() { # <name> <summary> <paths>
  printf -- '---\ntitle: T\nsummary: %s\nissue: "%s"\nkind: guide\npaths: %s\nupdated: 2026-01-01\nsources: ["#1"]\n---\n' \
    "$2" "${1%%-*}" "$3" >"docs/wiki/$1.md"
}
# refused <name> <mode> <message>: the command fails with the message and changes no file
refused() {
  local before status=0
  before=$(snapshot)
  # shellcheck disable=SC2086
  "$gen" $2 >"$tmp/log" 2>&1 || status=$?
  [[ $status == 1 ]] || die "$1: exit $status, want 1"
  grep -qF -- "$3" "$tmp/log" || die "$1: no message '$3'"
  [[ $(snapshot) == "$before" ]] || die "$1: files changed"
  ok "$1"
}
stale() { refused "$1" --check 'Run: scripts/docs-index.sh'; }
generate() { "$gen" >"$tmp/log" 2>&1 || die "generate failed"; }

mkdir -p docs/ADR docs/wiki
for f in docs/index.md docs/ADR/README.md docs/wiki/README.md; do
  printf '# Head\n\n| my | table |\n\n%s\n%s\n\nTail without newline' \
    '<!-- docs-index:begin (scripts/docs-index.sh) -->' '<!-- docs-index:end -->' >"$f"
done
adr 9-old 2026-01-01 'Old | one' 10-new
adr 10-new 2026-01-02 '"Say \"hi\" #1 \\\\ x" # note' 'null # note'
adr INTERNAL-b 2026-01-01 B
adr INTERNAL-B2 2026-01-01 B2
wiki INTERNAL-z "'Z''s docs'" '[a/**, "b,{c,d}"] # note'
wiki 2-a 'A docs' '[x]'
stale "never generated"
generate

# Expected content is written out by hand. Text around the markers is unchanged.
wrap() {
  printf '# Head\n\n| my | table |\n\n<!-- docs-index:begin (scripts/docs-index.sh) -->\n'
  cat
  printf '<!-- docs-index:end -->\n\nTail without newline'
}
same() { wrap | diff -u - "$1" >"$tmp/log" || die "content of $1"; }
same docs/ADR/README.md <<'TABLE'
| 문서 | 결정 | 날짜 | 대체됨 |
|---|---|---|---|
| [9-old](9-old.md) | Old \| one | 2026-01-01 | 10-new |
| [INTERNAL-B2](INTERNAL-B2.md) | B2 | 2026-01-01 | |
| [INTERNAL-b](INTERNAL-b.md) | B | 2026-01-01 | |
| [10-new](10-new.md) | Say "hi" #1 \ x | 2026-01-02 | |
TABLE
same docs/wiki/README.md <<'TABLE'
| 문서 | 종류 | 내용 | paths |
|---|---|---|---|
| [2-a](2-a.md) | guide | A docs | `x` |
| [INTERNAL-z](INTERNAL-z.md) | guide | Z's docs | `a/**`, `b,{c,d}` |
TABLE
same docs/index.md <<'TABLE'
| 문서 | 종류 | 요약 |
|---|---|---|
| [wiki/2-a.md](wiki/2-a.md) | wiki | A docs |
| [wiki/INTERNAL-z.md](wiki/INTERNAL-z.md) | wiki | Z's docs |
| [ADR/9-old.md](ADR/9-old.md) | ADR | Old \| one (대체됨) |
| [ADR/INTERNAL-B2.md](ADR/INTERNAL-B2.md) | ADR | B2 |
| [ADR/INTERNAL-b.md](ADR/INTERNAL-b.md) | ADR | B |
| [ADR/10-new.md](ADR/10-new.md) | ADR | Say "hi" #1 \ x |
TABLE
ok "tables, order and surrounding text"

before=$(snapshot)
generate
[[ $(snapshot) == "$before" ]] || die "second run changed files"
"$gen" --check >"$tmp/log" 2>&1 || die "--check fails right after generating"
ok "second run changes nothing"
commit base

adr 11-added 2026-01-03 Added
stale "added document"
git clean -qfd docs
sed -i 's/^title: B$/title: Renamed/' docs/ADR/INTERNAL-b.md
stale "changed title"
git checkout -q -- docs
rm docs/wiki/2-a.md
stale "deleted document"
git checkout -q -- docs

sed -i '/^summary:/d' docs/wiki/2-a.md
refused "missing summary" '' 'docs/wiki/2-a.md: frontmatter field summary'
git checkout -q -- docs
for value in '>-' 'First line'; do
  sed -i "s/^title: B\$/title: $value\n  next line/" docs/ADR/INTERNAL-b.md
  refused "multi-line title ($value)" '' 'docs/ADR/INTERNAL-b.md: frontmatter field title'
  git checkout -q -- docs
done
sed -i '/docs-index:end/d' docs/index.md
refused "missing marker" '' 'docs/index.md: needs exactly one'
git checkout -q -- docs

# Two branches each add an ADR at the same place in the tables.
git switch -qc one
adr 20-one 2026-02-01 One; generate; commit one
git switch -q main
adr 21-two 2026-02-01 Two; generate; commit two
if git merge -q one >"$tmp/log" 2>&1; then die "merge was expected to conflict"; fi
for f in docs/index.md docs/ADR/README.md; do
  [[ $(row_count "$f" '<<<<<<<') == 1 ]] || die "no conflict in $f"
done
generate
for f in docs/index.md docs/ADR/README.md; do
  if grep -E '^(<<<<<<<|=======|>>>>>>>)' "$f" >"$tmp/log"; then die "conflict markers in $f"; fi
  for name in 20-one 21-two; do
    [[ $(row_count "$f" "($([[ $f == docs/index.md ]] && echo ADR/)$name.md)") == 1 ]] || die "$name in $f"
  done
done
"$gen" --check >"$tmp/log" 2>&1 || die "--check fails after resolving"
commit merged
ok "table conflict resolved"

# Conflicts that need a decision stay for a person.
git switch -qc left
sed -i 's/^# Head/# Left/' docs/index.md; commit left
git switch -q main
sed -i 's/^# Head/# Right/' docs/index.md; commit right
if git merge -q left >"$tmp/log" 2>&1; then die "merge was expected to conflict"; fi
refused "conflict outside the table" '' 'docs/index.md: resolve the conflict outside'
git merge --abort
git switch -qc title-left
sed -i 's/^title: B$/title: L/' docs/ADR/INTERNAL-b.md; generate; commit left
git switch -q main
sed -i 's/^title: B$/title: R/' docs/ADR/INTERNAL-b.md; generate; commit right
if git merge -q title-left >"$tmp/log" 2>&1; then die "merge was expected to conflict"; fi
refused "conflict in frontmatter" '' 'docs/ADR/INTERNAL-b.md: resolve the conflict in the document'
git merge --abort
printf '<<<<<<< HEAD\na\n=======\nb\n>>>>>>> x\n' >>docs/wiki/2-a.md
refused "conflict in document body" '' 'docs/wiki/2-a.md: resolve the conflict in the document'

status=0
"$gen" --chekc >"$tmp/log" 2>&1 || status=$?
[[ $status == 2 ]] || die "unknown option: exit $status, want 2"
ok "unknown option (exit 2)"
