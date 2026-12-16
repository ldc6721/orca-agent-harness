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
    cmp "$root/skills/$name/templates/$file" "$dir/templates/$file"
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

# Run the installed branch check against local repositories. No GitHub access is needed.
awk '/^## 작업 브랜치 확인$/ { section=1 } section && /^```sh$/ { block=1; next }
     block && /^```$/ { exit } block' "$codex/references/coordinator.md" > "$tmp/check-branch.sh"
test -s "$tmp/check-branch.sh"

assert_branch_check() (
  cd "$1"
  actual=$(sh "$tmp/check-branch.sh")
  if [[ $actual != "$2" ]]; then
    printf 'Branch check in %s: expected %s, got %s\n' "$1" "$2" "$actual" >&2
    exit 1
  fi
)

repo="$tmp/branch-check"
remote="$tmp/remote.git"
git init -q -b master "$repo"
git init -q --bare -b release/stable "$remote"
(cd "$repo"
  printf 'original\n' > tracked
  git add tracked
  git -c user.name=Test -c user.email=test@example.invalid commit -qm initial
  git branch main
  git branch release/stable

  assert_branch_check "$repo" 'default master'
  git switch -q main
  assert_branch_check "$repo" 'default main'
  git switch -qc manual-work
  assert_branch_check "$repo" 'work manual-work'

  git remote add origin "$remote"
  git push -q origin release/stable master
  git switch -q master
  assert_branch_check "$repo" 'work master'
  git switch -q release/stable
  assert_branch_check "$repo" 'default release/stable'

  printf 'staged\n' > tracked
  git add tracked
  printf 'unstaged\n' >> tracked
  printf 'untracked\n' > scratch
  before_switch=$(git status --porcelain)
  git switch -qc new-work
  assert_branch_check "$repo" 'work new-work'
  git switch -q manual-work
  assert_branch_check "$repo" 'work manual-work'
  [[ $(git status --porcelain) == "$before_switch" ]]
  [[ $(git show :tracked) == staged ]]
  [[ $(cat tracked) == $'staged\nunstaged' && $(cat scratch) == untracked ]]

  git --git-dir="$remote" symbolic-ref HEAD refs/heads/master
  git switch -q master
  assert_branch_check "$repo" 'default master'
  git worktree add -qb issue-49 "$tmp/issue-49" HEAD
  assert_branch_check "$tmp/issue-49" 'work issue-49'
  assert_branch_check "$repo" 'default master'
  git switch -q --detach
  assert_branch_check "$repo" detached
)

echo keep > "$codex/SKILL.md"
if "$root/scripts/install-skill.sh" 2>/dev/null; then exit 1; fi
[[ $(cat "$claude/SKILL.md") == keep ]]
[[ $(git status --porcelain) == "$before" && $(cat AGENTS.md) == keep ]]
