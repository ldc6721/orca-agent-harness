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
echo keep > "$codex/SKILL.md"
if "$root/scripts/install-skill.sh" 2>/dev/null; then exit 1; fi
[[ $(cat "$claude/SKILL.md") == keep ]]
[[ $(git status --porcelain) == "$before" && $(cat AGENTS.md) == keep ]]
