#!/usr/bin/env bash
# Install or update the Coordinator harness from this repo into another Git repo.
# Usage: scripts/install-harness.sh <target-repo> [--dry-run]
# Harness files are copied over (re-running updates them). Project files are created only
# when missing: .harness/config, scripts/verify.sh, docs/. AGENTS.md gets the harness block
# inserted or replaced; CLAUDE.md gets "@AGENTS.md". Nothing is committed.
set -euo pipefail

target=${1:?usage: install-harness.sh <target-repo> [--dry-run]}
dry=${2:-}
src=$(git rev-parse --show-toplevel)
target=$(git -C "$target" rev-parse --show-toplevel) || { echo "not a Git repo: $1" >&2; exit 1; }
[ "$src" != "$target" ] || { echo "target is this repo" >&2; exit 1; }

say() { printf '%-8s %s\n' "$1" "$2"; }
run() { if [ "$dry" = "--dry-run" ]; then :; else "$@"; fi; }

# Harness files: always the version from this repo.
copy() {
  local rel=$1
  if [ -e "$target/$rel" ] && cmp -s "$src/$rel" "$target/$rel"; then say same "$rel"; return; fi
  if [ -e "$target/$rel" ]; then say update "$rel"; else say add "$rel"; fi
  run mkdir -p "$(dirname "$target/$rel")"
  run cp -p "$src/$rel" "$target/$rel"
}
for rel in scripts/start-worker.sh scripts/dispatch-issue.sh scripts/check-issues.sh \
  scripts/harness-check.sh scripts/harness-config.sh \
  templates/worker-spec.md templates/agents-block.md .harness/coordinator.md; do
  copy "$rel"
done
for dir in "$src"/.agents/skills/*/; do
  name=$(basename "$dir")
  for f in "$dir"*; do copy ".agents/skills/$name/$(basename "$f")"; done
  link="$target/.claude/skills/$name"
  if [ -L "$link" ] && [ "$(readlink "$link")" = "../../.agents/skills/$name" ]; then
    say same ".claude/skills/$name"
  else
    [ ! -e "$link" ] || [ -L "$link" ] || { echo "refusing to replace non-link $link" >&2; exit 1; }
    say link ".claude/skills/$name"
    run mkdir -p "$target/.claude/skills"
    run ln -sfn "../../.agents/skills/$name" "$link"
  fi
done

# Project files: created once, then owned by the target project.
create() {
  local rel=$1 content=$2
  if [ -e "$target/$rel" ]; then say keep "$rel"; return; fi
  say create "$rel"
  run mkdir -p "$(dirname "$target/$rel")"
  if [ "$dry" != "--dry-run" ]; then printf '%s' "$content" > "$target/$rel"; fi
}
base=$(git -C "$target" symbolic-ref --short -q refs/remotes/origin/HEAD 2>/dev/null || true)
base=${base#origin/}
[ -n "$base" ] || base=$(git -C "$target" rev-parse --abbrev-ref HEAD)
create .harness/config "BASE_BRANCH=$base
SETUP=run
COORDINATOR_AGENT=claude
"
create scripts/verify.sh '#!/usr/bin/env bash
# Repository verification. Coordinators, Workers and humans run the same command.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

fail=0
check() { if "$@"; then echo "ok   $*"; else echo "FAIL $*"; fail=1; fi; }

# Project checks: add build, test and lint here, for example: check npm test

check scripts/harness-check.sh

exit "$fail"
'
run chmod +x "$target/scripts/verify.sh"
create docs/wiki/index.md '# Wiki index

| 문서 | 내용 |
|---|---|
'
create docs/decisions/.gitkeep ''
create docs/history/.gitkeep ''

# AGENTS.md: insert or replace the harness block, keep everything else.
agents="$target/AGENTS.md"
block="$src/templates/agents-block.md"
if [ ! -e "$agents" ]; then
  say create AGENTS.md
  if [ "$dry" != "--dry-run" ]; then
    { printf '# %s\n\n' "$(basename "$target")"; cat "$block"; } > "$agents"
  fi
elif grep -q '<!-- harness:begin -->' "$agents"; then
  if diff -q <(sed -n '/<!-- harness:begin -->/,/<!-- harness:end -->/p' "$agents") "$block" >/dev/null; then
    say same "AGENTS.md block"
  else
    say update "AGENTS.md block"
    if [ "$dry" != "--dry-run" ]; then
      awk -v blockfile="$block" '
        /<!-- harness:begin -->/ { while ((getline line < blockfile) > 0) print line; skip = 1; next }
        /<!-- harness:end -->/ { skip = 0; next }
        !skip { print }' "$agents" > "$agents.tmp" && mv "$agents.tmp" "$agents"
    fi
  fi
else
  say append "AGENTS.md block"
  if [ "$dry" != "--dry-run" ]; then { printf '\n'; cat "$block"; } >> "$agents"; fi
fi

claude="$target/CLAUDE.md"
if [ -e "$claude" ] && grep -qx '@AGENTS.md' "$claude"; then
  say same "CLAUDE.md @AGENTS.md"
else
  say append "CLAUDE.md @AGENTS.md"
  if [ "$dry" != "--dry-run" ]; then printf '@AGENTS.md\n' >> "$claude"; fi
fi

gitignore="$target/.gitignore"
if [ -e "$gitignore" ] && grep -qx '.work/' "$gitignore"; then
  say same ".gitignore .work/"
else
  say append ".gitignore .work/"
  if [ "$dry" != "--dry-run" ]; then printf '.work/\n' >> "$gitignore"; fi
fi

cat <<EOF

Next steps (not done by this script):
  1. Review .harness/config (BASE_BRANCH=$base, SETUP, COORDINATOR_AGENT) and the AGENTS.md project intro.
  2. Add the project's build, test and lint checks to scripts/verify.sh, then run it.
  3. orca repo add --path $target        # if Orca does not list it yet
  4. orca skills install --skill orchestration --skill orca-cli
  5. Commit on $base, then dispatch a small test issue (docs/wiki/porting.md, section 5).
EOF
