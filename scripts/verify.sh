#!/usr/bin/env bash
# Repository verification. Coordinators and humans run the same command.
# Project checks go first; the harness checks run last.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

fail=0
check() { if "$@"; then echo "ok   $*"; else echo "FAIL $*"; fail=1; fi; }

check scripts/skill-test.sh

check scripts/harness-check.sh
check scripts/pstack-test.sh
check scripts/setup-test.sh
check scripts/check-issues-test.sh
check scripts/dispatch-issue-test.sh
check scripts/docs-index-test.sh
check scripts/docs-index.sh --check

exit "$fail"
