#!/usr/bin/env bash
# Checks that the Coordinator harness is installed and consistent. Called by scripts/verify.sh.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

fail=0
check() { if "$@"; then echo "ok   $*"; else echo "FAIL $*"; fail=1; fi; }

harness_scripts=(dispatch-issue check-issues check-docs harness-check harness-config verify pstack-test)
for opt in install-pstack check-issues-test dispatch-issue-test; do
  [ ! -f "scripts/$opt.sh" ] || harness_scripts+=("$opt")
done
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

check grep -qxE '[0-9]+\.[0-9]+\.[0-9]+' VERSION
check test -f LICENSE

config_set() { scripts/harness-config.sh "$1" >/dev/null; }
for key in BASE_BRANCH SETUP COORDINATOR_AGENT; do
  check config_set "$key"
done

# AGENTS.md carries the same harness block as templates/AGENTS.md, the file other repos copy.
block() { sed -n '/<!-- harness:begin -->/,/<!-- harness:end -->/p' "$1"; }
block_matches() { [ -n "$(block templates/AGENTS.md)" ] && diff -q <(block AGENTS.md) <(block templates/AGENTS.md) >/dev/null; }
check block_matches
check grep -qx '@AGENTS.md' CLAUDE.md
# .github/ISSUE-WRITING.md is a copy of templates/ISSUE-WRITING.md, the file other repos copy.
check cmp -s templates/ISSUE-WRITING.md .github/ISSUE-WRITING.md

# A dangling link is evidence of a broken installation even when -e is false.
pstack="$HOME/.agents/plugins/pstack"
link="$HOME/.agents/skills/poteto-mode"
broken_skill=0
for skill in "$HOME/.agents/skills/"*; do
  [[ -L $skill && ! -e $skill ]] || continue
  case "$(readlink "$skill")" in
    ../plugins/pstack/skills/*|"$pstack"/skills/*)
      check test -e "$skill"
      broken_skill=1
      ;;
  esac
done
if [[ $broken_skill == 1 || -e $pstack || -L $pstack || -e $link || -L $link ]]; then
  for file in "$pstack/skills/poteto-mode/SKILL.md" "$pstack/docs/harness/claude-code.md"; do
    check test -f "$file"
    check test -r "$file"
    check test -s "$file"
  done
  check test -L "$link"
  check test "$link" -ef "$pstack/skills/poteto-mode"
else
  echo "skip pstack (not installed)"
fi

# The issue template must pass the same check dispatch-issue.sh runs on issue bodies.
check scripts/check-issues.sh .github/ISSUE_TEMPLATE/task.md
if [ -d docs ]; then
  check scripts/check-docs.sh
fi

exit "$fail"
