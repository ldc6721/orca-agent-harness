#!/usr/bin/env bash
# Regression cases for scripts/check-issues.sh. Called by scripts/verify.sh.
# Each case writes one issue body and checks the exit code: 0 passes, 1 is missing a section.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

fail=0
# expect <exit-code> <name> <printf-format body>
expect() {
  local want=$1 name=$2 got=0
  # shellcheck disable=SC2059
  printf -- "$3" >"$tmp/$name.md"
  scripts/check-issues.sh "$tmp/$name.md" >/dev/null || got=$?
  if [ "$got" -eq "$want" ]; then
    echo "ok   $name (exit $got)"
  else
    echo "FAIL $name: exit $got, want $want"
    fail=1
  fi
}

ok='## Problem\nx\n\n## Acceptance Criteria\n1. y\n'

expect 0 plain "$ok"
expect 0 template "$(sed 's/%/%%/g' .github/ISSUE_TEMPLATE/task.md)"
expect 1 missing-ac '## Problem\nx\n'
expect 1 heading-in-multiline-comment '## Problem\n<!--\n## Acceptance Criteria\n-->\n'
expect 0 closing-hashes '## Problem ##\nx\n## Acceptance Criteria #\ny\n'
expect 0 crlf '## Problem\r\nx\r\n## Acceptance Criteria\r\ny\r\n'

# A fence closes only on the same character, at least as long, with nothing but spaces after it.
# shellcheck disable=SC2016 # The backticks are literal Markdown fences.
expect 1 backtick-info-does-not-close '## Problem\n```\n```js\n## Acceptance Criteria\n```\n'
expect 1 tilde-info-does-not-close '## Problem\n~~~\n~~~ text\n## Acceptance Criteria\n~~~\n'
# shellcheck disable=SC2016 # The backticks are literal Markdown fences.
expect 1 shorter-does-not-close '## Problem\n````\n```\n## Acceptance Criteria\n````\n'
# shellcheck disable=SC2016 # The backticks are literal Markdown fences.
expect 1 other-char-does-not-close '## Problem\n```\n~~~\n## Acceptance Criteria\n```\n'
# shellcheck disable=SC2016 # The backticks are literal Markdown fences.
expect 0 longer-closes '## Problem\n```js\n## Acceptance Criteria\n`````\n## Acceptance Criteria\n'
expect 0 trailing-space-closes '## Problem\n~~~\n~~~  \n## Acceptance Criteria\n'

# Inline HTML comments are not part of the heading text.
expect 0 inline-comment '## Problem <!-- note -->\nx\n## Acceptance Criteria <!-- x -->\ny\n'
expect 0 inline-comment-before-hashes '## Problem <!-- a --> ##\nx\n## <!-- b --> Acceptance Criteria <!-- c -->\ny\n'
expect 1 heading-only-comment '## Problem\n## <!-- Acceptance Criteria -->\n'

exit "$fail"
