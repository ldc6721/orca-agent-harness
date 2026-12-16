#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/test home"
pstack="$HOME/.agents/plugins/pstack"
link="$HOME/.agents/skills/poteto-mode"
mkdir -p "$HOME"

expect_status() {
  local status=0
  scripts/harness-check.sh > "$tmp/log" 2>&1 || status=$?
  if [[ $status != "$1" ]]; then
    cat "$tmp/log" >&2
    echo "FAIL $2: expected $1, got $status" >&2
    exit 1
  fi
  echo "ok   pstack: $2"
}

expect_status 0 "not installed"
mkdir -p "$HOME/.agents/skills" "$HOME/.agents/plugins"
ln -s ../plugins/other/skills/example "$HOME/.agents/skills/example"
expect_status 0 "unrelated dangling link"
architect="$HOME/.agents/skills/architect"
ln -s ../plugins/pstack/skills/architect "$architect"
expect_status 1 "orphaned pstack skill link"
unlink "$architect"
ln -s missing "$pstack"
expect_status 1 "dangling plugin path"
unlink "$pstack"
ln -s ../plugins/pstack/skills/poteto-mode "$link"
expect_status 1 "dangling link without plugin"
mkdir -p "$pstack/skills/poteto-mode" "$pstack/docs/harness"
echo skill > "$link/SKILL.md"
expect_status 1 "missing Claude Code adapter"
adapter="$pstack/docs/harness/claude-code.md"
: > "$adapter"
expect_status 1 "empty Claude Code adapter"
echo adapter > "$adapter"
expect_status 0 "installed"
ln -s ../plugins/pstack/skills/architect "$architect"
expect_status 1 "dangling secondary skill link"
mkdir "$pstack/skills/architect"
expect_status 0 "valid secondary skill link"
: > "$link/SKILL.md"
expect_status 1 "empty skill"
unlink "$link/SKILL.md"
expect_status 1 "missing skill"
echo skill > "$link/SKILL.md"
unlink "$link"
expect_status 1 "missing Codex link"
ln -s missing "$link"
expect_status 1 "dangling Codex link with plugin"
unlink "$link"
ln -s "$pstack/docs" "$link"
expect_status 1 "wrong Codex link target"
