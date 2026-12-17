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
export DISPATCH_TEST_PROMPT="$tmp/prompt"
export DISPATCH_TEST_COMMENT="$tmp/comment"
export CODEX_HOME="$tmp/codex"
export CLAUDE_CONFIG_DIR="$tmp/claude"
unset CODEX_THREAD_ID CLAUDECODE CLAUDE_CODE_SESSION_ID HARNESS_BASE_BRANCH HARNESS_SETUP
unset HARNESS_COORDINATOR_AGENT HARNESS_COORDINATOR_MODEL HARNESS_COORDINATOR_EFFORT
codex_sessions="$CODEX_HOME/sessions/2026/12/15"
claude_sessions="$CLAUDE_CONFIG_DIR/projects/dispatch"
mkdir -p "$codex_sessions" "$claude_sessions"
cat >"$codex_sessions/rollout-time-codex-full.jsonl" <<'EOF'
{"type":"turn_context","payload":{"model":"old-codex","effort":"low"}}
{"type":"turn_context","payload":{"model":"codex-live","effort":"high"}}
EOF
cat >"$codex_sessions/rollout-time-codex-model-only.jsonl" <<'EOF'
{"type":"turn_context","payload":{"model":"old-codex","effort":"low"}}
{"type":"turn_context","payload":{"model":"codex-current"}}
EOF
cat >"$claude_sessions/claude-full.jsonl" <<'EOF'
{"type":"assistant","isSidechain":false,"message":{"model":"old-claude"},"effort":"medium"}
{"type":"assistant","isSidechain":false,"message":{"model":"claude-live"},"effort":"xhigh"}
{"type":"assistant","isSidechain":true,"message":{"model":"worker-claude"},"effort":"low"}
{"type":"assistant","isSidechain":false,"message":{"model":"<synthetic>"}}
EOF
cat >"$claude_sessions/claude-effort-only.jsonl" <<'EOF'
{"type":"assistant","isSidechain":false,"message":{"model":"old-claude"},"effort":"medium"}
{"type":"assistant","isSidechain":false,"effort":"high"}
EOF
printf 'model = "config-codex"\nmodel_reasoning_effort = "low"\n' >"$CODEX_HOME/config.toml"
printf '{"model":"config-claude","effortLevel":"low"}\n' >"$CLAUDE_CONFIG_DIR/settings.json"
mkdir -p "$tmp/bin" "$tmp/repo/scripts" "$tmp/repo/.harness"
cp scripts/{dispatch-issue,harness-config,check-issues}.sh "$tmp/repo/scripts/"
cp .harness/config "$tmp/repo/.harness/"
mkdir -p "$tmp/repo/skills/example"
echo original >"$tmp/repo/skills/example/SKILL.md"
base=$(scripts/harness-config.sh BASE_BRANCH)
git init -q --initial-branch="$base" "$tmp/repo"
cd "$tmp/repo"
[[ ! -e AGENTS.md && ! -e CLAUDE.md && ! -e .github/ISSUE-WRITING.md ]]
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
while [ $# -gt 0 ]; do
  case "$1" in
    --prompt) printf '%s\n' "$2" >"$DISPATCH_TEST_PROMPT"; shift ;;
    --comment) printf '%s\n' "$2" >"$DISPATCH_TEST_COMMENT"; shift ;;
  esac
  shift
done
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

cat >"$tmp/expected-prompt" <<'EOF'
이 worktree의 작업 대상은 GitHub Issue #12입니다. 설치된 orca-agent-harness 스킬로 이 이슈를 처리하세요.
먼저 설치된 스킬의 SKILL.md와 references/coordinator.md를 읽으세요. 두 파일 중 하나라도 읽을 수 없거나 비어 있으면 이유를 알리고 구현이나 PR 작업을 시작하기 전에 멈추세요.
진행 상황, 질문, 중단 사유, 최종 안내는 한국어로 작성하세요. 코드, 명령, 경로, 오류 메시지는 원문 그대로 인용할 수 있습니다.
EOF
printf '%s\n' '이슈 #12: 코디네이터 시작' >"$tmp/expected-comment"

# Each selection must work with the same Issue-only gh calls in both modes.
selects() {
  local name=$1 want=$2 default=$3 options=$4 actual
  shift 4
  sed -i "s/^COORDINATOR_AGENT=.*/COORDINATOR_AGENT=$default/" .harness/config
  git -c user.name=Test -c user.email=test@example.invalid -c commit.gpgsign=false \
    -c core.hooksPath=/dev/null commit -qam "$name" --allow-empty

  rm -f "$tmp/calls" "$DISPATCH_TEST_PROMPT" "$DISPATCH_TEST_COMMENT"
  env "$@" scripts/dispatch-issue.sh 12 >"$tmp/dispatch"
  diff -u "$tmp/dispatch-calls" "$tmp/calls"
  grep -q -- '--name issue-12 ' "$tmp/dispatch"
  grep -q -- '--issue 12 ' "$tmp/dispatch"
  grep -q -- "--agent $want " "$tmp/dispatch"
  diff -u "$tmp/expected-prompt" "$DISPATCH_TEST_PROMPT"
  diff -u "$tmp/expected-comment" "$DISPATCH_TEST_COMMENT"
  actual=$(<"$tmp/dispatch")
  if [[ $actual != *" --json${options:+ $options} " ]]; then
    printf 'FAIL %s: expected options %s, got %s\n' "$name" "${options:-<none>}" "${actual##* --json }"
    exit 1
  fi

  rm "$tmp/calls"
  env "$@" scripts/dispatch-issue.sh 12 --dry-run >"$tmp/dry-run"
  diff -u "$tmp/issue-reads" "$tmp/calls"
  diff -u "$tmp/dispatch" "$tmp/dry-run"
  echo "ok   $name (dispatch and dry run select $want)"
}

selects from-codex codex claude '--model codex-live --effort high' CODEX_THREAD_ID=codex-full
selects from-claude claude codex '--model claude-live --effort xhigh' CLAUDECODE=1 CLAUDE_CODE_SESSION_ID=claude-full
selects explicit-beats-codex claude codex '' CODEX_THREAD_ID=codex-full HARNESS_COORDINATOR_AGENT=claude
selects explicit-beats-claude codex claude '' CLAUDECODE=1 CLAUDE_CODE_SESSION_ID=claude-full HARNESS_COORDINATOR_AGENT=codex
selects cross-agent-effort claude codex '--effort low' \
  CODEX_THREAD_ID=codex-full HARNESS_COORDINATOR_AGENT=claude HARNESS_COORDINATOR_EFFORT=low
selects cross-agent-model-and-effort codex claude '--model target-codex --effort medium' \
  CLAUDECODE=1 CLAUDE_CODE_SESSION_ID=claude-full HARNESS_COORDINATOR_AGENT=codex \
  HARNESS_COORDINATOR_MODEL=target-codex HARNESS_COORDINATOR_EFFORT=medium
selects same-agent-model-override codex claude '--model target-codex --effort high' \
  CODEX_THREAD_ID=codex-full HARNESS_COORDINATOR_AGENT=codex HARNESS_COORDINATOR_MODEL=target-codex
selects same-agent-effort-override claude codex '--model claude-live --effort medium' \
  CLAUDECODE=1 CLAUDE_CODE_SESSION_ID=claude-full HARNESS_COORDINATOR_EFFORT=medium
selects session-model-only codex claude '--model codex-current' CODEX_THREAD_ID=codex-model-only
selects session-effort-only claude codex '--effort high' CLAUDECODE=1 CLAUDE_CODE_SESSION_ID=claude-effort-only
selects codex-without-record codex claude '' CODEX_THREAD_ID=other-thread
selects claude-without-session-id claude codex '--effort low' CLAUDECODE=1 HARNESS_COORDINATOR_EFFORT=low
selects plain-terminal-claude claude claude ''
selects plain-terminal-codex codex codex '--model target-codex' HARNESS_COORDINATOR_MODEL=target-codex
selects nested-agents-claude claude claude '' CODEX_THREAD_ID=codex-full CLAUDECODE=1 CLAUDE_CODE_SESSION_ID=claude-full
selects nested-agents-codex codex codex '' CODEX_THREAD_ID=codex-full CLAUDECODE=1 CLAUDE_CODE_SESSION_ID=claude-full
selects nested-agents-explicit claude codex '--effort low' CODEX_THREAD_ID=codex-full CLAUDECODE=1 \
  CLAUDE_CODE_SESSION_ID=claude-full HARNESS_COORDINATOR_AGENT=claude HARNESS_COORDINATOR_EFFORT=low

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
echo changed >skills/example/SKILL.md
blocked 12 'harness files differ' 'gh issue view 12 --json state --jq .state' \
  'gh issue view 12 --json body --jq .body'
git checkout -q -- skills

rejects no-args
rejects unknown-option 12 --json
rejects misspelled-dry-run 12 --dryrun
rejects empty-second 12 ''
rejects options-swapped --dry-run 12
rejects three-args 12 --dry-run extra
rejects three-args-dry-run-last 12 extra --dry-run

exit "$fail"
