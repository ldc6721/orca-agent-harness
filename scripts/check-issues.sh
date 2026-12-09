#!/usr/bin/env bash
# Check that issue bodies have the sections a Coordinator works from.
# Usage: scripts/check-issues.sh <issues-dir | issue-file.md>
#   A directory: check every *.md under it. One .md file: check only that file.
#   scripts/dispatch-issue.sh saves a GitHub issue body to a .md file and checks it here.
# Prints "<file>: missing ## <section>" for each gap and exits 1; exits 0 when all files pass.
# Exits 2 when the path is not a directory or an .md file.
# Headings inside fenced code blocks or HTML comments do not count.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

target=${1:?usage: check-issues.sh <issues-dir | issue-file.md>}
if [ -d "$target" ]; then
  list() { find "$target" -name '*.md' \( -type f -o -type l \) -print0 | sort -z; }
elif [ -f "$target" ] && [[ $target == *.md ]]; then
  list() { printf '%s\0' "$target"; }
else
  echo "issues directory or .md file not found: $target" >&2; exit 2
fi

required=("Problem" "Acceptance Criteria")

# Print the text of every level-2 ATX heading outside code fences and HTML comments.
headings() {
  local line rest fence="" in_comment=0 re_fence='^ {0,3}(```+|~~~+)'
  # A closing fence has nothing but spaces after it (CommonMark).
  local re_close='^ {0,3}(```+|~~~+)[[:space:]]*$'
  local re_h2='^ {0,3}##[[:space:]]+(.*[^[:space:]#])([[:space:]]+#+)?[[:space:]]*$'
  while IFS= read -r line || [ -n "$line" ]; do
    line=${line%$'\r'}
    if [ -n "$fence" ]; then
      # Same character, at least as long as the opening fence.
      [[ $line =~ $re_close ]] && [[ ${BASH_REMATCH[1]} == "$fence"* ]] && fence=""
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
    # Drop inline comments, so "## Problem <!-- note -->" is the heading "Problem".
    while [[ $line == *"<!--"*"-->"* ]]; do
      rest=${line#*<!--}
      line=${line%%<!--*}${rest#*-->}
    done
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
done < <(list)

if [ "$fail" -eq 0 ]; then
  echo "ok   $count issue file(s) have required sections"
fi
exit "$fail"
