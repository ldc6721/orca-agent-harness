#!/usr/bin/env bash
# Start a Coordinator for a GitHub issue in its own Orca worktree.
# Usage: scripts/dispatch-issue.sh <issue-number> [--dry-run]
# --dry-run prints the Orca command without creating a worktree.
# Any other arguments (no arguments, an unknown option, three or more) print the usage
# to stderr and exit 2 before calling gh or orca.
# Settings come from .harness/config (BASE_BRANCH, SETUP, COORDINATOR_AGENT);
# HARNESS_<KEY> in the environment overrides one for a single run.
# The Coordinator is the kind of Agent that runs this script, Codex or Claude Code.
# HARNESS_COORDINATOR_AGENT overrides that; COORDINATOR_AGENT applies when the Agent is unknown.
# HARNESS_COORDINATOR_MODEL and HARNESS_COORDINATOR_EFFORT override session settings.
set -euo pipefail

session_settings() {
  local kind=$1 id
  local -a logs
  case "$kind" in
    codex) id=${CODEX_THREAD_ID:-} ;;
    claude) id=${CLAUDE_CODE_SESSION_ID:-} ;;
  esac
  [[ $id =~ ^[[:alnum:]_-]+$ ]] || return 0
  command -v jq >/dev/null || return 0

  case "$kind" in
    codex) logs=("${CODEX_HOME:-$HOME/.codex}"/sessions/*/*/*/rollout-*-"$id".jsonl) ;;
    claude) logs=("${CLAUDE_CONFIG_DIR:-$HOME/.claude}"/projects/*/"$id".jsonl) ;;
  esac
  [[ ${#logs[@]} -eq 1 && -f ${logs[0]} && -r ${logs[0]} ]] || return 0

  jq -Rnr --arg kind "$kind" '
    def option: if type == "string" and (test("[[:cntrl:]]") | not) then . else "" end;
    reduce (inputs | try fromjson catch empty | objects) as $row (null;
      if $kind == "codex" and $row.type == "turn_context" then
        $row.payload | [.model, .effort]
      elif $kind == "claude" and $row.type == "assistant" and $row.isSidechain == false
           and $row.message.model != "<synthetic>" then
        [$row.requestedModel // $row.message.model, $row.effort]
      else . end
    ) | (. // [null, null])[] | option
  ' "${logs[0]}" 2>/dev/null
}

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
requester=
case "${CODEX_THREAD_ID:+codex}:${CLAUDECODE:+claude}" in
  codex:) requester=codex ;;
  :claude) requester=claude ;;
  codex:claude)
    if [ -z "${HARNESS_COORDINATOR_AGENT:-}" ]; then
      echo "both Codex and Claude Code variables are set; using COORDINATOR_AGENT (set HARNESS_COORDINATOR_AGENT to choose)" >&2
    fi ;;
esac
agent=${HARNESS_COORDINATOR_AGENT:-$requester}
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

# The new worktree starts from the base branch, so the harness must be committed there.
git diff --quiet "$base" -- AGENTS.md CLAUDE.md .harness .github scripts templates \
  || { echo "harness files differ from $base; commit them on $base before dispatch" >&2; exit 1; }

prompt="You are the Coordinator for GitHub issue #$num. Read AGENTS.md and follow it. The \"실행 목표\" section of AGENTS.md defines your goal, when you are done, and when to stop. Leave PR approval and merge to a human. Start with: gh issue view $num --json title,body,comments"

cmd=(orca worktree create --repo "path:$root" --name "issue-$num" --base-branch "$base"
  --no-parent --setup "$setup" --agent "$agent" --issue "$num"
  --comment "issue #$num: coordinator started" --prompt "$prompt" --json)

model=${HARNESS_COORDINATOR_MODEL:-}
effort=${HARNESS_COORDINATOR_EFFORT:-}
if [[ $requester == "$agent" && ( -z $model || -z $effort ) ]]; then
  {
    IFS= read -r session_model || :
    IFS= read -r session_effort || :
  } < <(session_settings "$requester")
  model=${model:-$session_model}
  effort=${effort:-$session_effort}
fi
if [ -n "$model" ]; then cmd+=(--model "$model"); fi
if [ -n "$effort" ]; then cmd+=(--effort "$effort"); fi

if [ "$dry" = "--dry-run" ]; then
  printf '%q ' "${cmd[@]}"; echo
else
  "${cmd[@]}"
fi
