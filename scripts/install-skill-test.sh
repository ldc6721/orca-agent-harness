#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/test home"
git init -q "$tmp/project"
cd "$tmp/project"
echo keep > AGENTS.md
before=$(git status --porcelain)

name=orca-agent-harness
claude=$HOME/.claude/skills/$name
codex=$HOME/.agents/skills/$name
mkdir -p "$(dirname "$claude")"
ln -s missing "$claude"
if "$root/scripts/install-skill.sh" 2>/dev/null; then exit 1; fi
[[ $(readlink "$claude") == missing && ! -e $codex ]]
unlink "$claude"

"$root/scripts/install-skill.sh"
for dir in "$codex" "$claude"; do
  cmp "$root/skills/$name/SKILL.md" "$dir/SKILL.md"
  for file in AGENTS.md ISSUE-WRITING.md; do
    cmp "$root/templates/$file" "$dir/templates/$file"
  done
done

(
  git init -q "$tmp/target"
  cd "$tmp/target"
  for dir in "$codex" "$claude"; do
    # Resolve the Coordinator link from the installed entry point, with no repo templates.
    entry="$dir/SKILL.md"
    grep -qx "name: $name" "$entry"
    workflow=$(sed -n 's/.*\[Coordinator 절차\](\([^)]*\)).*/\1/p' "$entry")
    test -n "$workflow"
    test -r "$dir/$workflow"
    test -s "$dir/$workflow"
    cmp "$root/skills/$name/references/coordinator.md" "$dir/$workflow"
    grep -qx '## 실행 목표' "$dir/$workflow"
    grep -Fq 'gh issue view <N> --comments' "$dir/$workflow"
    if grep -nE 'scripts/|\.harness/|\.github/ISSUE_TEMPLATE/|check-issues\.sh' \
        "$entry" "$dir/$workflow" "$dir/templates/"*.md; then
      exit 1
    else
      [[ $? == 1 ]]
    fi
  done

  awk '/^```markdown$/ { draft=1; next } draft && /^```$/ { exit } draft' \
    "$codex/templates/ISSUE-WRITING.md" > "$tmp/draft.md"
  grep '^## ' "$tmp/draft.md" | diff -u - <(printf '## Problem\n## Acceptance Criteria\n## Constraints\n')
  [[ -z $(git status --porcelain) ]]
)

echo keep > "$codex/SKILL.md"
if "$root/scripts/install-skill.sh" 2>/dev/null; then exit 1; fi
[[ $(cat "$claude/SKILL.md") == keep ]]
[[ $(git status --porcelain) == "$before" && $(cat AGENTS.md) == keep ]]
