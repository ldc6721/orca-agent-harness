#!/usr/bin/env bash
# Argument and Agent selection cases for scripts/dispatch-issue.sh. Called by scripts/verify.sh.
# Stub gh and orca come first on PATH and record each call, so no case reaches the network or makes a worktree.
# Arguments: a good case must reach gh. Each bad case must exit 2, print the usage to stderr, and call neither gh nor orca.
# Agent selection: a dispatch and its --dry-run must both give orca the wanted --agent.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/bin"
for c in gh orca; do
  printf '#!/bin/sh\necho "%s $*" >> "%s/calls"\nexit 1\n' "$c" "$tmp" >"$tmp/bin/$c"
  chmod +x "$tmp/bin/$c"
done

fail=0
# rejects <name> [args...]
rejects() {
  local name=$1 got=0
  shift
  rm -f "$tmp/calls"
  PATH="$tmp/bin:$PATH" scripts/dispatch-issue.sh "$@" >/dev/null 2>"$tmp/err" || got=$?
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

# proceeds <name> [args...]: the arguments pass, so the script goes on to read the issue with gh.
proceeds() {
  local name=$1
  shift
  rm -f "$tmp/calls"
  PATH="$tmp/bin:$PATH" scripts/dispatch-issue.sh "$@" >/dev/null 2>&1 || true
  if grep -q '^gh issue view ' "$tmp/calls" 2>/dev/null; then
    echo "ok   $name (reads the issue)"
  else
    echo "FAIL $name: did not reach gh issue view"; fail=1
  fi
}

proceeds number 12
proceeds number-dry-run 12 --dry-run

rejects no-args
rejects unknown-option 12 --json
rejects misspelled-dry-run 12 --dryrun
rejects empty-second 12 ''
rejects options-swapped --dry-run 12
rejects three-args 12 --dry-run extra
rejects three-args-dry-run-last 12 extra --dry-run

# The selection cases dispatch from a temporary repo, so the state of this checkout cannot stop them.
repo="$tmp/repo"
mkdir -p "$repo/.harness" "$tmp/ready"
cp -R scripts "$repo/scripts"
cp .harness/config "$repo/.harness/config"
touch "$repo/AGENTS.md" "$repo/CLAUDE.md"
mkdir "$repo/.github" "$repo/templates"
touch "$repo/.github/keep" "$repo/templates/keep"
git -C "$repo" init -q
git -C "$repo" add -A
git -C "$repo" -c user.name=test -c user.email=test@example.com -c commit.gpgsign=false commit -qm base

# gh answers as an open, well-formed issue in Ready. A Status change is the only call with option=.
cat >"$tmp/ready/gh" <<'EOF'
#!/bin/sh
case "$*" in
  *"--json state"*) echo OPEN ;;
  *"--json body"*) printf '## Problem\n\np\n\n## Acceptance Criteria\n\n1. a\n' ;;
  "repo view"*) echo owner/repo ;;
  *option=*) echo "$*" >>"$CALLS/status" ;;
  "api graphql"*) printf 'item\tproject\tfield\tReady=r;In progress=p\tReady\n' ;;
  *) echo "unexpected gh $*" >&2; exit 1 ;;
esac
EOF
cat >"$tmp/ready/orca" <<'EOF'
#!/bin/sh
printf '%s\n' "$@" >>"$CALLS/orca"
EOF
chmod +x "$tmp/ready/gh" "$tmp/ready/orca"

# dispatch [VAR=value...] -- [--dry-run]: run it with only the given Agent variables set.
dispatch() {
  local vars=()
  while [ "$1" != -- ]; do vars+=("$1"); shift; done
  shift
  rm -rf "$tmp/seen"
  mkdir "$tmp/seen"
  (
    cd "$repo"
    env -u CODEX_THREAD_ID -u CLAUDECODE -u HARNESS_COORDINATOR_AGENT -u HARNESS_SETUP -u HARNESS_PROJECT_URL \
      HARNESS_BASE_BRANCH=HEAD CALLS="$tmp/seen" PATH="$tmp/ready:$PATH" ${vars[@]+"${vars[@]}"} \
      scripts/dispatch-issue.sh 12 "$@"
  )
}

# selects <name> <want> <config-default> [VAR=value...]
selects() {
  local name=$1 want=$2 default=$3 real dry
  shift 3
  sed -i.bak "s/^COORDINATOR_AGENT=.*/COORDINATOR_AGENT=$default/" "$repo/.harness/config"
  git -C "$repo" -c user.name=test -c user.email=test@example.com -c commit.gpgsign=false commit -qam "$name" --allow-empty

  if ! dispatch "$@" -- >/dev/null 2>"$tmp/err"; then
    echo "FAIL $name: dispatch failed: $(cat "$tmp/err")"; fail=1; return
  fi
  real=$(sed -n '/^--agent$/{n;p;}' "$tmp/seen/orca")
  if ! grep -q 'option=p' "$tmp/seen/status" 2>/dev/null; then
    echo "FAIL $name: dispatch did not set In progress"; fail=1; return
  fi

  if ! dispatch "$@" -- --dry-run >"$tmp/out" 2>"$tmp/err"; then
    echo "FAIL $name: --dry-run failed: $(cat "$tmp/err")"; fail=1; return
  fi
  dry=$(sed -n 's/^orca .* --agent \([^ ]*\) .*/\1/p' "$tmp/out")
  if [ -n "$(ls -A "$tmp/seen")" ]; then
    echo "FAIL $name: --dry-run called orca or changed the Status"; fail=1
  elif [ "$real" != "$want" ] || [ "$dry" != "$want" ]; then
    echo "FAIL $name: --agent '$real', --dry-run '$dry', want '$want'"; fail=1
  else
    echo "ok   $name (--agent $want)"
  fi
}

selects from-codex codex claude CODEX_THREAD_ID=t
selects from-claude claude codex CLAUDECODE=1
selects explicit-beats-codex claude codex CODEX_THREAD_ID=t HARNESS_COORDINATOR_AGENT=claude
selects explicit-beats-claude codex claude CLAUDECODE=1 HARNESS_COORDINATOR_AGENT=codex
selects plain-terminal-claude claude claude
selects plain-terminal-codex codex codex
selects nested-agents-claude claude claude CODEX_THREAD_ID=t CLAUDECODE=1
selects nested-agents-codex codex codex CODEX_THREAD_ID=t CLAUDECODE=1

exit "$fail"
