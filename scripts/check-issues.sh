#!/usr/bin/env bash
# Check that every issues/**/*.md file has the sections a Coordinator works from.
# Usage: scripts/check-issues.sh [issues-dir]
# Prints "<file>: missing <section>" for each gap and exits 1; exits 0 when all files pass.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

dir=${1:-issues}
[ -d "$dir" ] || { echo "issues directory not found: $dir" >&2; exit 2; }

required=("## Problem" "## Acceptance Criteria")
fail=0
count=0
while IFS= read -r -d '' f; do
  count=$((count + 1))
  for section in "${required[@]}"; do
    # Exact heading line; trailing whitespace and CRLF tolerated.
    if ! grep -qE "^${section}[[:space:]]*$" "$f"; then
      echo "$f: missing $section"
      fail=1
    fi
  done
done < <(find "$dir" -type f -name '*.md' -print0 | sort -z)

if [ "$fail" -eq 0 ]; then
  echo "ok   $count issue file(s) have required sections"
fi
exit "$fail"
