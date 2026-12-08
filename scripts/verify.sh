#!/usr/bin/env bash
# Repository verification. Coordinators and humans run the same command.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

fail=0
check() { if "$@"; then echo "ok   $*"; else echo "FAIL $*"; fail=1; fi; }

for f in scripts/*.sh; do
  check bash -n "$f"
  check test -x "$f"
done
if command -v shellcheck >/dev/null; then
  check shellcheck scripts/*.sh
else
  echo "skip shellcheck (not installed)"
fi
for d in .agents/skills/*/; do
  name=$(basename "$d")
  check test -f "$d/SKILL.md"
  check test -f ".claude/skills/$name/SKILL.md"   # Claude reads skills through this link
done
check test -f AGENTS.md
check grep -qx '@AGENTS.md' CLAUDE.md
check scripts/check-issues.sh

exit "$fail"
