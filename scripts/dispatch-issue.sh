#!/usr/bin/env bash
# Start a Coordinator for a local issue file in its own Orca worktree.
# Usage: scripts/dispatch-issue.sh <issue-number> [--dry-run]
# Env:   COORDINATOR_AGENT (default: claude)
set -euo pipefail

num=${1:?usage: dispatch-issue.sh <issue-number> [--dry-run]}
dry=${2:-}
root=$(git rev-parse --show-toplevel)
agent=${COORDINATOR_AGENT:-claude}

shopt -s nullglob
files=("$root"/issues/"$(printf '%04d' "$num")"-*.md)
[ ${#files[@]} -eq 1 ] || { echo "expected one issues/$(printf '%04d' "$num")-*.md, found ${#files[@]}" >&2; exit 1; }
rel=${files[0]#"$root"/}

# Check only the target issue, before anything else, so a malformed issue never reaches orca.
if ! out=$(cd "$root" && scripts/check-issues.sh "$rel" 2>&1); then
  printf '%s\n' "$out" >&2
  echo "issue format check failed; fix $rel before dispatch" >&2
  exit 1
fi

# A new worktree only sees committed files.
git -C "$root" ls-files --error-unmatch "$rel" >/dev/null 2>&1 \
  || { echo "$rel is not committed; commit it before dispatch" >&2; exit 1; }
git -C "$root" diff --quiet HEAD -- "$rel" AGENTS.md CLAUDE.md scripts \
  || { echo "uncommitted changes in issue or harness files; commit them before dispatch" >&2; exit 1; }

base=$(git -C "$root" rev-parse --abbrev-ref HEAD)
prompt="You are the Coordinator for issue #$num. Read AGENTS.md, then resolve $rel. Follow AGENTS.md for verification, commits and the Report."

# --setup skip: the repo setup hook is not needed for this repo.
cmd=(orca worktree create --repo "path:$root" --name "issue-$num" --base-branch "$base"
  --no-parent --setup skip --agent "$agent" --comment "issue #$num: coordinator started"
  --prompt "$prompt" --json)

if [ "$dry" = "--dry-run" ]; then
  printf '%q ' "${cmd[@]}"; echo
else
  "${cmd[@]}"
fi
