#!/usr/bin/env bash
# Start a Coordinator for a local issue file in its own Orca worktree.
# Usage: scripts/dispatch-issue.sh <issue-number> [--dry-run]
# Settings come from .harness/config (BASE_BRANCH, SETUP, COORDINATOR_AGENT);
# HARNESS_<KEY> in the environment overrides one for a single run.
set -euo pipefail

num=${1:?usage: dispatch-issue.sh <issue-number> [--dry-run]}
dry=${2:-}
root=$(git rev-parse --show-toplevel)
cd "$root"
base=$(scripts/harness-config.sh BASE_BRANCH)
setup=$(scripts/harness-config.sh SETUP)
agent=$(scripts/harness-config.sh COORDINATOR_AGENT)
case "$setup" in run|skip|inherit) ;; *) echo "SETUP must be run, skip or inherit, not '$setup'" >&2; exit 1 ;; esac

shopt -s nullglob
files=(issues/"$(printf '%04d' "$num")"-*.md)
[ ${#files[@]} -eq 1 ] || { echo "expected one issues/$(printf '%04d' "$num")-*.md, found ${#files[@]}" >&2; exit 1; }
rel=${files[0]}

# Check only the target issue, before anything else, so a malformed issue never reaches orca.
if ! out=$(scripts/check-issues.sh "$rel" 2>&1); then
  printf '%s\n' "$out" >&2
  echo "issue format check failed; fix $rel before dispatch" >&2
  exit 1
fi

# The new worktree starts from the base branch, so the issue and harness must be committed there.
git cat-file -e "$base:$rel" 2>/dev/null \
  || { echo "$rel is not committed on $base; commit it there before dispatch" >&2; exit 1; }
git diff --quiet "$base" -- "$rel" AGENTS.md CLAUDE.md .harness scripts templates .agents \
  || { echo "issue or harness files differ from $base; commit them on $base before dispatch" >&2; exit 1; }

prompt="You are the Coordinator for issue #$num. Read AGENTS.md and .harness/coordinator.md, then resolve $rel. Follow .harness/coordinator.md for verification, commits and the Report."

cmd=(orca worktree create --repo "path:$root" --name "issue-$num" --base-branch "$base"
  --no-parent --setup "$setup" --agent "$agent" --comment "issue #$num: coordinator started"
  --prompt "$prompt" --json)

if [ "$dry" = "--dry-run" ]; then
  printf '%q ' "${cmd[@]}"; echo
else
  "${cmd[@]}"
fi
