#!/usr/bin/env bash
# Checks that the Coordinator harness is installed and consistent. Called by scripts/verify.sh.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

fail=0
check() { if "$@"; then echo "ok   $*"; else echo "FAIL $*"; fail=1; fi; }

harness_scripts=(start-worker dispatch-issue check-issues harness-check harness-config verify)
[ ! -f scripts/install-harness.sh ] || harness_scripts+=(install-harness)
harness_files=()
for s in "${harness_scripts[@]}"; do
  f="scripts/$s.sh"
  harness_files+=("$f")
  check test -x "$f"
  check bash -n "$f"
done
if command -v shellcheck >/dev/null; then
  check shellcheck "${harness_files[@]}"
else
  echo "skip shellcheck (not installed)"
fi

config_set() { scripts/harness-config.sh "$1" >/dev/null; }
for key in BASE_BRANCH SETUP COORDINATOR_AGENT; do
  check config_set "$key"
done
check test -f .harness/coordinator.md
check test -f templates/worker-spec.md

# AGENTS.md carries the harness block exactly as templates/agents-block.md has it.
block_matches() {
  diff -q <(sed -n '/<!-- harness:begin -->/,/<!-- harness:end -->/p' AGENTS.md) templates/agents-block.md >/dev/null
}
check block_matches
check grep -qx '@AGENTS.md' CLAUDE.md

for d in .agents/skills/*/; do
  [ -d "$d" ] || continue
  name=$(basename "$d")
  check test -f "$d/SKILL.md"
  check test -f ".claude/skills/$name/SKILL.md"   # Claude reads skills through this link
done

if [ -d issues ]; then
  check scripts/check-issues.sh
fi

exit "$fail"
