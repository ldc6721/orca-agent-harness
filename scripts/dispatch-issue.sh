#!/usr/bin/env bash
# Start a Coordinator for a GitHub issue in its own Orca worktree.
# Only an issue whose Project Status is Ready starts; dispatch then sets it to In progress.
# Usage: scripts/dispatch-issue.sh <issue-number> [--dry-run]
# --dry-run prints the commands and changes neither worktrees nor the Status.
# Any other arguments (no arguments, an unknown option, three or more) print the usage
# to stderr and exit 2 before gh, orca or the Status is touched.
# Settings come from .harness/config (BASE_BRANCH, SETUP, COORDINATOR_AGENT, PROJECT_URL);
# HARNESS_<KEY> in the environment overrides one for a single run.
# The Coordinator is the kind of Agent that runs this script, Codex or Claude Code.
# HARNESS_COORDINATOR_AGENT overrides that; COORDINATOR_AGENT applies when the Agent is unknown.
set -euo pipefail

case "$#:${2-}" in
  1: | 2:--dry-run) ;;
  *) echo "usage: scripts/dispatch-issue.sh <issue-number> [--dry-run]" >&2; exit 2 ;;
esac
num=$1
dry=${2:-}
[[ $num =~ ^[0-9]+$ ]] || { echo "issue number must be digits: $num" >&2; exit 1; }
root=$(git rev-parse --show-toplevel)
cd "$root"
base=$(scripts/harness-config.sh BASE_BRANCH)
setup=$(scripts/harness-config.sh SETUP)

# Codex sets CODEX_THREAD_ID and Claude Code sets CLAUDECODE in every shell command they run.
# One started inside the other inherits its variable, so both together do not say which one asked.
agent=
if [ -z "${HARNESS_COORDINATOR_AGENT:-}" ]; then
  case "${CODEX_THREAD_ID:+codex}:${CLAUDECODE:+claude}" in
    codex:) agent=codex ;;
    :claude) agent=claude ;;
    codex:claude) echo "both Codex and Claude Code variables are set; using COORDINATOR_AGENT (set HARNESS_COORDINATOR_AGENT to choose)" >&2 ;;
  esac
fi
[ -n "$agent" ] || agent=$(scripts/harness-config.sh COORDINATOR_AGENT)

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

# Only a human moves an issue to Ready (.github/ISSUE-WRITING.md).
status=$(scripts/issue-status.sh "$num")
[ "$status" = Ready ] \
  || { echo "issue #$num Status is '$status', not Ready; a human moves it to Ready before dispatch" >&2; exit 1; }

# The new worktree starts from the base branch, so the harness must be committed there.
git diff --quiet "$base" -- AGENTS.md CLAUDE.md .harness .github scripts templates \
  || { echo "harness files differ from $base; commit them on $base before dispatch" >&2; exit 1; }

prompt="You are the Coordinator for GitHub issue #$num. Read AGENTS.md and follow it. Start with: gh issue view $num --json title,body,comments"

cmd=(orca worktree create --repo "path:$root" --name "issue-$num" --base-branch "$base"
  --no-parent --setup "$setup" --agent "$agent" --issue "$num"
  --comment "issue #$num: coordinator started" --prompt "$prompt" --json)

if [ "$dry" = "--dry-run" ]; then
  printf '%q ' "${cmd[@]}"; echo
  echo "then: scripts/issue-status.sh $num 'In progress'  (Status Ready -> In progress)"
else
  "${cmd[@]}"
  scripts/issue-status.sh "$num" "In progress"
fi
