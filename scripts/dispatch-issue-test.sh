#!/usr/bin/env bash
# Argument cases for scripts/dispatch-issue.sh. Called by scripts/verify.sh.
# Stub gh and orca come first on PATH and record each call, so no case reaches the network.
# A good case must reach gh. Each bad case must exit 2, print the usage to stderr, and call neither gh nor orca.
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

exit "$fail"
