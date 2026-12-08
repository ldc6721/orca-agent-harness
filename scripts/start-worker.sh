#!/usr/bin/env bash
# Start one supervised Orca worker for the Coordinator.
# Usage: scripts/start-worker.sh <review|research|edit> <spec-file> [agent] [--dry-run]
#   review, research  read-only; shares the Coordinator worktree (--worktree current)
#   edit              changes files; new child worktree branched from the Coordinator's HEAD
# After it starts, end your turn. Orca wakes you with the worker's worker_done.
set -euo pipefail

kind=${1:?usage: start-worker.sh <review|research|edit> <spec-file> [agent] [--dry-run]}
spec=${2:?spec file required}
agent=${3:-claude}
dry=${4:-}
[ -f "$spec" ] || { echo "spec file not found: $spec" >&2; exit 1; }

cmd=(orca orchestration worker-start --environment local --spec-file "$spec" --agent "$agent")
case "$kind" in
  review|research)
    cmd+=(--worktree current) ;;
  edit)
    # The child worktree only sees committed work.
    [ -z "$(git status --porcelain)" ] \
      || { echo "commit your changes first: the edit worker branches from HEAD" >&2; exit 1; }
    branch=$(git rev-parse --abbrev-ref HEAD)
    cmd+=(--worktree new-child --base-branch "$branch" --setup skip
      --name "$branch-$(basename "$spec" .md)") ;;
  *) echo "kind must be review, research or edit" >&2; exit 1 ;;
esac
cmd+=(--json)

if [ "$dry" = "--dry-run" ]; then
  printf '%q ' "${cmd[@]}"; echo
else
  "${cmd[@]}"
fi
