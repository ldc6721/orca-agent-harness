#!/usr/bin/env bash
# Check that every issues/**/*.md file has the sections a Coordinator works from.
# Usage: scripts/check-issues.sh [issues-dir]
# Prints "<file>: missing <section>" for each gap and exits 1; exits 0 when all files pass.
# Headings inside fenced code blocks or HTML comments do not count.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

dir=${1:-issues}
[ -d "$dir" ] || { echo "issues directory not found: $dir" >&2; exit 2; }

required=("Problem" "Acceptance Criteria")

# Print the text of every level-2 ATX heading outside code fences and HTML comments.
headings() {
  local line fence="" in_comment=0 re_fence='^ {0,3}(```+|~~~+)'
  local re_h2='^ {0,3}##[[:space:]]+(.*[^[:space:]#])([[:space:]]+#+)?[[:space:]]*$'
  while IFS= read -r line || [ -n "$line" ]; do
    line=${line%$'\r'}
    if [ -n "$fence" ]; then
      [[ $line =~ $re_fence ]] && [[ ${BASH_REMATCH[1]} == "$fence"* ]] && fence=""
      continue
    fi
    if [ "$in_comment" -eq 1 ]; then
      [[ $line == *"-->"* ]] && in_comment=0
      continue
    fi
    if [[ $line =~ $re_fence ]]; then fence=${BASH_REMATCH[1]}; continue; fi
    if [[ $line =~ ^\ {0,3}\<!-- ]]; then
      [[ ${line#*<!--} == *"-->"* ]] || in_comment=1
      continue
    fi
    if [[ $line =~ $re_h2 ]]; then printf '%s\n' "${BASH_REMATCH[1]}"; fi
  done < "$1"
  return 0
}

fail=0
count=0
while IFS= read -r -d '' f; do
  count=$((count + 1))
  found=$(headings "$f")
  for section in "${required[@]}"; do
    if ! grep -qxF -- "$section" <<< "$found"; then
      echo "$f: missing ## $section"
      fail=1
    fi
  done
done < <(find "$dir" -name '*.md' \( -type f -o -type l \) -print0 | sort -z)

if [ "$fail" -eq 0 ]; then
  echo "ok   $count issue file(s) have required sections"
fi
exit "$fail"
