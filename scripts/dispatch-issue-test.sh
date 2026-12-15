#!/usr/bin/env bash
# Dispatch behavior and argument cases for scripts/dispatch-issue.sh. Called by scripts/verify.sh.
# Stub gh and orca come first on PATH and record each call, so no case reaches the network.
# Only GitHub Issue reads are allowed. Orca records the command without creating a worktree.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export PATH="$tmp/bin:$PATH"
export DISPATCH_TEST_CALLS="$tmp/calls"
unset CODEX_THREAD_ID CLAUDECODE HARNESS_BASE_BRANCH HARNESS_SETUP HARNESS_COORDINATOR_AGENT HARNESS_PROJECT_URL
mkdir -p "$tmp/bin" "$tmp/repo/scripts" "$tmp/repo/.harness"
cp scripts/{dispatch-issue,harness-config,check-issues}.sh "$tmp/repo/scripts/"
cp .harness/config "$tmp/repo/.harness/"
base=$(scripts/harness-config.sh BASE_BRANCH)
git init -q --initial-branch="$base" "$tmp/repo"
cd "$tmp/repo"
git add .
git -c user.name=Test -c user.email=test@example.invalid -c commit.gpgsign=false \
  -c core.hooksPath=/dev/null commit -qm 'Set up dispatch fixtures'

cat >"$tmp/bin/gh" <<'STUB'
#!/usr/bin/env bash
printf 'gh %s\n' "$*" >>"$DISPATCH_TEST_CALLS"
case "$*" in
  'issue view 12 --json state --jq .state') echo OPEN ;;
  'issue view 13 --json state --jq .state') echo CLOSED ;;
  'issue view 12 --json body --jq .body') printf '## Problem\n\nExample\n\n## Acceptance Criteria\n\n1. Example\n' ;;
  'issue view 14 --json state --jq .state') echo OPEN ;;
  'issue view 14 --json body --jq .body') echo '## Problem' ;;
  *) printf 'Unexpected gh call: %s\n' "$*" >&2; exit 99 ;;
esac
STUB

cat >"$tmp/bin/orca" <<'STUB'
#!/usr/bin/env bash
printf 'orca %s\n' "$1 $2" >>"$DISPATCH_TEST_CALLS"
printf 'orca '
printf '%q ' "$@"
printf '\n'
STUB
chmod +x "$tmp/bin/"{gh,orca}

fail=0
# rejects <name> [args...]
rejects() {
  local name=$1 got=0
  shift
  rm -f "$tmp/calls"
  scripts/dispatch-issue.sh "$@" >/dev/null 2>"$tmp/err" || got=$?
  if [ "$got" -ne 2 ]; then
    echo "FAIL $name: exit $got, want 2"; fail=1
  elif [ -e "$tmp/calls" ]; then
    echo "FAIL $name: called $(tr '\n' ';' <"$tmp/calls")"; fail=1
  elif ! grep -q '^usage: ' "$tmp/err"; then
    echo "FAIL $name: no usage on stderr"; fail=1
  else
    echo "ok   $name (exit 2)"
  fi
}

printf '%s\n' 'gh issue view 12 --json state --jq .state' \
  'gh issue view 12 --json body --jq .body' >"$tmp/issue-reads"
cp "$tmp/issue-reads" "$tmp/dispatch-calls"
echo 'orca worktree create' >>"$tmp/dispatch-calls"

# Each selection must work with the same Issue-only gh calls in both modes.
selects() {
  local name=$1 want=$2 default=$3
  shift 3
  sed -i "s/^COORDINATOR_AGENT=.*/COORDINATOR_AGENT=$default/" .harness/config
  git -c user.name=Test -c user.email=test@example.invalid -c commit.gpgsign=false \
    -c core.hooksPath=/dev/null commit -qam "$name" --allow-empty

  rm -f "$tmp/calls"
  env "$@" scripts/dispatch-issue.sh 12 >"$tmp/dispatch"
  diff -u "$tmp/dispatch-calls" "$tmp/calls"
  grep -q -- '--name issue-12 ' "$tmp/dispatch"
  grep -q -- '--issue 12 ' "$tmp/dispatch"
  grep -q -- "--agent $want " "$tmp/dispatch"

  rm "$tmp/calls"
  env "$@" scripts/dispatch-issue.sh 12 --dry-run >"$tmp/dry-run"
  diff -u "$tmp/issue-reads" "$tmp/calls"
  diff -u "$tmp/dispatch" "$tmp/dry-run"
  echo "ok   $name (dispatch and dry run select $want)"
}

selects from-codex codex claude CODEX_THREAD_ID=t
selects from-claude claude codex CLAUDECODE=1
selects explicit-beats-codex claude codex CODEX_THREAD_ID=t HARNESS_COORDINATOR_AGENT=claude
selects explicit-beats-claude codex claude CLAUDECODE=1 HARNESS_COORDINATOR_AGENT=codex
selects plain-terminal-claude claude claude
selects plain-terminal-codex codex codex
selects nested-agents-claude claude claude CODEX_THREAD_ID=t CLAUDECODE=1
selects nested-agents-codex codex codex CODEX_THREAD_ID=t CLAUDECODE=1

blocked() {
  local issue=$1 reason=$2 result=0
  shift 2
  rm "$tmp/calls"
  scripts/dispatch-issue.sh "$issue" >/dev/null 2>"$tmp/err" || result=$?
  test "$result" -eq 1
  grep -Fq "$reason" "$tmp/err"
  printf '%s\n' "$@" >"$tmp/expected-calls"
  diff -u "$tmp/expected-calls" "$tmp/calls"
  echo "ok   issue #$issue rejected ($reason)"
}
blocked 13 'is CLOSED' 'gh issue view 13 --json state --jq .state'
blocked 14 'format check failed' 'gh issue view 14 --json state --jq .state' \
  'gh issue view 14 --json body --jq .body'

rejects no-args
rejects unknown-option 12 --json
rejects misspelled-dry-run 12 --dryrun
rejects empty-second 12 ''
rejects options-swapped --dry-run 12
rejects three-args 12 --dry-run extra
rejects three-args-dry-run-last 12 extra --dry-run

exit "$fail"
