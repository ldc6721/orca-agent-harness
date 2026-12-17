#!/usr/bin/env bash
# Checks the skill folder that users install. Called by scripts/verify.sh; needs no network or npx.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME=$tmp/home
name=orca-agent-harness
# `npx skills add` copies only this folder, so test a copy outside the repository.
skill=$tmp/$name
cp -R "$root/skills/$name" "$skill"

# Every relative link in the folder's documents must reach a real file in the folder.
# Code spans and fenced code hold examples, not links. The CLI does not install
# linked folders, so a path through a symbolic link fails too.
check_links() {
  local dir=$1 doc target path links=0 bad=0
  # shellcheck disable=SC2016 # The backticks are literal Markdown code spans, not command substitution.
  local strip_code_spans='s/`[^`]*`//g'
  while IFS= read -r -d '' doc; do
    while IFS= read -r target; do
      # Skip anchors in the same document and URLs with a scheme.
      if [[ -z $target || $target =~ ^(#|[A-Za-z][A-Za-z0-9+.-]*:) ]]; then continue; fi
      links=$((links + 1))
      path=$(realpath -ms "$(dirname "$doc")/${target%%#*}")
      if [[ $path != "$dir"/* || ! -f $path || $(realpath -m "$path") != "$path" ]]; then
        echo "broken link in ${doc#"$dir"/}: $target" >&2
        bad=1
      fi
    done < <(awk '/^ *(```|~~~)/ { fence = !fence; next } !fence' "$doc" | sed "$strip_code_spans" |
      grep -oE '\]\([^)]*\)|^ {0,3}\[[^]]+\]: *[^ ]+' | sed -E 's/^\]\(//; s/^ *\[[^]]+\]: *//; s/\)$//; s/ .*//')
  done < <(find "$dir" -name '*.md' -print0)
  [[ $links -gt 0 && $bad == 0 ]]
}

dir=$(realpath "$skill")
check_links "$dir"
# The check must notice a missing template and a link that leaves the folder.
for file in AGENTS.md ISSUE-WRITING.md; do
  rm -rf "$tmp/broken"
  cp -R "$dir" "$tmp/broken"
  rm "$tmp/broken/templates/$file"
  if check_links "$(realpath "$tmp/broken")" 2>/dev/null; then
    echo "link check missed a removed template: $file" >&2
    exit 1
  fi
done
for link in '[x](templates/a:b.md)' '[x](missing.md#a:b)' '[x]: missing.md' '[x](../outside.md)'; do
  rm -rf "$tmp/broken"
  cp -R "$dir" "$tmp/broken"
  echo outside > "$tmp/outside.md"
  printf '\n%s\n' "$link" >> "$tmp/broken/SKILL.md"
  if check_links "$(realpath "$tmp/broken")" 2>/dev/null; then
    echo "link check missed: $link" >&2
    exit 1
  fi
done
rm -rf "$tmp/broken"
cp -R "$dir" "$tmp/broken"
mv "$tmp/broken/templates" "$tmp/templates"
ln -s ../templates "$tmp/broken/templates"
if check_links "$(realpath "$tmp/broken")" 2>/dev/null; then
  echo 'link check missed templates outside the folder' >&2
  exit 1
fi

(
  git init -q "$tmp/target"
  cd "$tmp/target"
  # Resolve the Coordinator link from the entry point, with no repo templates.
  entry="$skill/SKILL.md"
  grep -qx "name: $name" "$entry"
  workflow=$(sed -n 's/.*\[Coordinator 절차\](\([^)]*\)).*/\1/p' "$entry")
  test -n "$workflow"
  test -r "$skill/$workflow"
  test -s "$skill/$workflow"
  grep -qx '## 실행 목표' "$skill/$workflow"
  grep -Fq 'gh issue view <N> --comments' "$skill/$workflow"
  if grep -nE 'scripts/|\.harness/|\.github/ISSUE_TEMPLATE/|check-issues\.sh' \
      "$entry" "$skill/$workflow" "$skill/templates/"*.md; then
    exit 1
  else
    [[ $? == 1 ]]
  fi

  awk '/^```markdown$/ { draft=1; next } draft && /^```$/ { exit } draft' \
    "$skill/templates/ISSUE-WRITING.md" > "$tmp/draft.md"
  grep '^## ' "$tmp/draft.md" | diff -u - <(printf '## Problem\n## Acceptance Criteria\n## Constraints\n')
  [[ -z $(git status --porcelain) ]]
)

# Run the branch check against local repositories. No GitHub access is needed.
awk '/^## 작업 브랜치 확인$/ { section=1 } section && /^```sh$/ { block=1; next }
     block && /^```$/ { exit } block' "$skill/references/coordinator.md" > "$tmp/check-branch.sh"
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
