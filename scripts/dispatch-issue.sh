#!/usr/bin/env bash
# Start a Coordinator for a GitHub issue in its own Orca worktree.
# Usage: scripts/dispatch-issue.sh <issue-number> [--dry-run]
# Settings come from .harness/config (BASE_BRANCH, SETUP, COORDINATOR_AGENT);
# HARNESS_<KEY> in the environment overrides one for a single run.
set -euo pipefail

num=${1:?usage: dispatch-issue.sh <issue-number> [--dry-run]}
dry=${2:-}
[[ $num =~ ^[0-9]+$ ]] || { echo "issue number must be digits: $num" >&2; exit 1; }
root=$(git rev-parse --show-toplevel)
cd "$root"
base=$(scripts/harness-config.sh BASE_BRANCH)
setup=$(scripts/harness-config.sh SETUP)
agent=$(scripts/harness-config.sh COORDINATOR_AGENT)
case "$setup" in run|skip|inherit) ;; *) echo "SETUP must be run, skip or inherit, not '$setup'" >&2; exit 1 ;; esac

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# The issue must be open and carry the sections a Coordinator works from.
state=$(gh issue view "$num" --json state --jq .state) || { echo "cannot read GitHub issue #$num" >&2; exit 1; }
[ "$state" = OPEN ] || { echo "issue #$num is $state, not OPEN" >&2; exit 1; }
gh issue view "$num" --json body --jq .body > "$tmp/issue-$num.md"
if ! out=$(scripts/check-issues.sh "$tmp/issue-$num.md" 2>&1); then
  printf '%s\n' "${out//$tmp\//}" >&2
  echo "issue #$num format check failed; edit the issue before dispatch" >&2
  exit 1
fi

# The new worktree starts from the base branch, so the harness must be committed there.
git diff --quiet "$base" -- AGENTS.md CLAUDE.md .harness .github scripts templates \
  || { echo "harness files differ from $base; commit them on $base before dispatch" >&2; exit 1; }

prompt="You are the Coordinator for GitHub issue #$num. Read AGENTS.md and follow it. Start with: gh issue view $num --comments"

cmd=(orca worktree create --repo "path:$root" --name "issue-$num" --base-branch "$base"
  --no-parent --setup "$setup" --agent "$agent" --issue "$num"
  --comment "issue #$num: coordinator started" --prompt "$prompt" --json)

if [ "$dry" = "--dry-run" ]; then
  printf '%q ' "${cmd[@]}"; echo
else
  "${cmd[@]}"
fi
