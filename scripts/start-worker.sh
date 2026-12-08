#!/usr/bin/env bash
# Start one supervised Orca worker for the Coordinator.
# Usage: scripts/start-worker.sh <review|research|edit> <spec-file> [agent] [--dry-run]
#   review, research  read-only
#   edit              changes files and commits on the current branch; one at a time
# Every worker shares the Coordinator worktree (--worktree current).
# After it starts, end your turn. Orca wakes you with the worker's worker_done.
set -euo pipefail

kind=${1:?usage: start-worker.sh <review|research|edit> <spec-file> [agent] [--dry-run]}
spec=${2:?spec file required}
agent=${3:-claude}
dry=${4:-}
[ -f "$spec" ] || { echo "spec file not found: $spec" >&2; exit 1; }

case "$kind" in
  review|research) ;;
  edit)
    # Keep the worker's commits separate from the Coordinator's own work.
    [ -z "$(git status --porcelain)" ] \
      || { echo "commit your changes first: the edit worker commits on this branch" >&2; exit 1; } ;;
  *) echo "kind must be review, research or edit" >&2; exit 1 ;;
esac
cmd=(orca orchestration worker-start --environment local --spec-file "$spec" --agent "$agent"
  --worktree current --json)

if [ "$dry" = "--dry-run" ]; then
  printf '%q ' "${cmd[@]}"; echo
else
  "${cmd[@]}"
fi
