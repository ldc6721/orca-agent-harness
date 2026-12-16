#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
name=orca-agent-harness
skill=${HOME:?}/.agents/skills/$name
claude=$HOME/.claude/skills/$name

for path in "$skill" "$claude"; do
  if [[ -e $path || -L $path ]]; then
    echo "이미 설치 경로가 있습니다: $path" >&2
    exit 1
  fi
done

mkdir -p "$(dirname "$skill")" "$(dirname "$claude")"
mkdir "$skill"
trap 'rm -rf "$skill"' EXIT
mkdir "$skill/templates"
cp "$root/skills/$name"/templates/{AGENTS,ISSUE-WRITING}.md "$skill/templates/"
cp "$root/skills/$name/SKILL.md" "$skill/"
mkdir "$skill/references"
cp "$root/skills/$name/references/coordinator.md" "$skill/references/"
ln -s "$skill" "$claude"
trap - EXIT
printf '설치 완료: %s\n' "$skill"
