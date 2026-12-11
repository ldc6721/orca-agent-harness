#!/usr/bin/env bash
# Repository verification. Coordinators and humans run the same command.
# Project checks go first; the harness checks run last.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

fail=0
check() { if "$@"; then echo "ok   $*"; else echo "FAIL $*"; fail=1; fi; }

# Project checks: orca-agent-harness has no application code, so there are none yet.
# Add build, test and lint commands here, for example: check npm test

check scripts/harness-check.sh
check scripts/check-issues-test.sh
check scripts/dispatch-issue-test.sh

exit "$fail"
